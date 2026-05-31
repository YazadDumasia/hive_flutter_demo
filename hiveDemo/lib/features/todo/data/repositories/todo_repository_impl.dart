import 'package:hive_demo/core/errors/exceptions.dart';
import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/network/network_info.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:hive_demo/features/todo/data/datasources/todo_remote_datasource.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';
import 'package:hive_demo/features/todo/data/models/sync_action.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  final TodoLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  TodoRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Todo>>> getTodos({bool forceRefresh = false}) async {
    final isOnline = await networkInfo.isConnected;

    if (forceRefresh && isOnline) {
      try {
        final remoteTodos = await remoteDataSource.getTodos();
        await localDataSource.cacheTodos(remoteTodos);
        final cached = await localDataSource.getCachedTodos();
        return Right(cached);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message ?? 'Server error'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message ?? 'Cache error'));
      }
    }

    try {
      final cached = await localDataSource.getCachedTodos();
      if (cached.isNotEmpty) {
        return Right(cached);
      }

      if (isOnline) {
        final remoteTodos = await remoteDataSource.getTodos();
        await localDataSource.cacheTodos(remoteTodos);
        final freshCached = await localDataSource.getCachedTodos();
        return Right(freshCached);
      } else {
        return const Left(NetworkFailure('Offline and no cached data found.'));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message ?? 'Cache error'));
    }
  }

  @override
  Future<Either<Failure, Todo>> addTodo(Todo todo) async {
    final todoModel = TodoModel.fromEntity(todo);
    final isOnline = await networkInfo.isConnected;

    if (isOnline) {
      try {
        final syncedTodo = await remoteDataSource.addTodo(todoModel);
        await localDataSource.saveTodo(syncedTodo);
        return Right(syncedTodo);
      } catch (e) {
        // Fall back to offline queue if online request fails
        return await _queueOfflineAction(todoModel, 'ADD');
      }
    } else {
      return await _queueOfflineAction(todoModel, 'ADD');
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    final todoModel = TodoModel.fromEntity(todo);
    final isOnline = await networkInfo.isConnected;

    if (isOnline) {
      try {
        final syncedTodo = await remoteDataSource.updateTodo(todoModel);
        // Clear pending flags since successfully saved online
        final cleanTodo = syncedTodo.copyWith(isPendingSync: false, pendingAction: null) as TodoModel;
        await localDataSource.saveTodo(cleanTodo);
        return Right(cleanTodo);
      } catch (e) {
        // Fall back to offline queue
        return await _queueOfflineAction(todoModel, 'UPDATE');
      }
    } else {
      return await _queueOfflineAction(todoModel, 'UPDATE');
    }
  }

  @override
  Future<Either<Failure, String>> deleteTodo(String id) async {
    final isOnline = await networkInfo.isConnected;

    if (isOnline) {
      try {
        await remoteDataSource.deleteTodo(id);
        await localDataSource.deleteTodo(id);
        // Also remove any pending sync action for this ID if it was in the local queue
        await localDataSource.deleteSyncAction(id);
        return Right(id);
      } catch (e) {
        return await _queueOfflineDelete(id);
      }
    } else {
      return await _queueOfflineDelete(id);
    }
  }

  @override
  Future<Either<Failure, void>> syncPendingTodos() async {
    final isOnline = await networkInfo.isConnected;
    if (!isOnline) {
      return const Left(NetworkFailure('Failed to sync: No internet connection.'));
    }

    try {
      final pendingActions = await localDataSource.getPendingSyncActions();
      if (pendingActions.isEmpty) {
        return const Right(null);
      }

      for (final action in pendingActions) {
        try {
          if (action.actionType == 'ADD' && action.todo != null) {
            await remoteDataSource.addTodo(action.todo!);
          } else if (action.actionType == 'UPDATE' && action.todo != null) {
            await remoteDataSource.updateTodo(action.todo!);
          } else if (action.actionType == 'DELETE') {
            await remoteDataSource.deleteTodo(action.id);
          }

          // Delete sync action from queue upon successful remote operation
          await localDataSource.deleteSyncAction(action.id);

          // Update local status if item is not deleted
          if (action.actionType != 'DELETE' && action.todo != null) {
            final cleanTodo = action.todo!.copyWith(
              isPendingSync: false,
              pendingAction: null,
            ) as TodoModel;
            await localDataSource.saveTodo(cleanTodo);
          }
        } catch (e) {
          // If a single action fails (e.g. format error or bad item), we continue with the next items
          // to prevent blocking the entire sync queue
          continue;
        }
      }

      // Re-fetch clean list from the remote server to align perfectly
      try {
        final remoteTodos = await remoteDataSource.getTodos();
        await localDataSource.cacheTodos(remoteTodos);
      } catch (_) {
        // Safe to ignore if server fetch fails after syncing mutations
      }

      return const Right(null);
    } catch (e) {
      return Left(SyncFailure(e.toString()));
    }
  }

  // Helper method to write an offline queue addition or update action
  Future<Either<Failure, Todo>> _queueOfflineAction(TodoModel todo, String actionType) async {
    try {
      // Check if there is already an action for this todo ID
      final pendingActions = await localDataSource.getPendingSyncActions();
      final existingAction = pendingActions.firstWhere(
        (action) => action.id == todo.id,
        orElse: () => SyncAction(id: '', actionType: '', timestamp: DateTime.now()),
      );

      String finalActionType = actionType;
      if (existingAction.id.isNotEmpty && existingAction.actionType == 'ADD') {
        // If it was already a pending ADD, keep it as ADD (since it is not yet on the server,
        // updating it locally just keeps it as a pending ADD with the updated fields!)
        finalActionType = 'ADD';
      }

      final pendingTodo = todo.copyWith(
        isPendingSync: true,
        pendingAction: finalActionType,
      ) as TodoModel;

      // Save to local cache box so it is immediately visible in the UI
      await localDataSource.saveTodo(pendingTodo);

      // Save to the sync queue box
      final syncAction = SyncAction(
        id: todo.id,
        actionType: finalActionType,
        todo: pendingTodo,
        timestamp: DateTime.now(),
      );
      await localDataSource.addSyncAction(syncAction);

      return Right(pendingTodo);
    } catch (e) {
      return Left(CacheFailure('Failed to cache offline changes: $e'));
    }
  }

  // Helper method to write an offline delete action
  Future<Either<Failure, String>> _queueOfflineDelete(String id) async {
    try {
      final pendingActions = await localDataSource.getPendingSyncActions();
      final existingAction = pendingActions.firstWhere(
        (action) => action.id == id,
        orElse: () => SyncAction(id: '', actionType: '', timestamp: DateTime.now()),
      );

      if (existingAction.id.isNotEmpty && existingAction.actionType == 'ADD') {
        // Optimization: If the todo was created offline and was never synced to the server,
        // we can simply delete the todo locally and remove the sync action entirely!
        await localDataSource.deleteTodo(id);
        await localDataSource.deleteSyncAction(id);
      } else {
        // Normal flow: Delete the todo locally so it disappears from UI immediately,
        // and record a DELETE sync action to delete it from the server when online.
        await localDataSource.deleteTodo(id);
        
        final syncAction = SyncAction(
          id: id,
          actionType: 'DELETE',
          todo: null,
          timestamp: DateTime.now(),
        );
        await localDataSource.addSyncAction(syncAction);
      }

      return Right(id);
    } catch (e) {
      return Left(CacheFailure('Failed to record offline deletion: $e'));
    }
  }
}
