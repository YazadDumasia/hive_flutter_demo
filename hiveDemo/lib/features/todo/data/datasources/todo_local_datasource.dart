import 'package:hive_demo/core/errors/exceptions.dart';
import 'package:hive_demo/core/services/hive_database_service.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';
import 'package:hive_demo/features/todo/data/models/sync_action.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getCachedTodos();
  Future<void> cacheTodos(List<TodoModel> todos);
  Future<void> saveTodo(TodoModel todo);
  Future<void> deleteTodo(String id);
  
  // Offline sync actions outbox
  Future<List<SyncAction>> getPendingSyncActions();
  Future<void> addSyncAction(SyncAction action);
  Future<void> deleteSyncAction(String actionId);
  Future<void> clearSyncQueue();
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final HiveDatabaseService<TodoModel> todoDb;
  final HiveDatabaseService<SyncAction> syncQueueDb;

  TodoLocalDataSourceImpl({
    required this.todoDb,
    required this.syncQueueDb,
  });

  @override
  Future<List<TodoModel>> getCachedTodos() async {
    try {
      if (todoDb.isBoxEmpty) {
        return [];
      }
      return todoDb.getAllValues();
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> cacheTodos(List<TodoModel> todos) async {
    try {
      // Clear the current box to ensure we align exactly with the server's clean state,
      // EXCEPT we don't want to clear locally created, unsynced todos!
      // Let's filter out and keep any unsynced todos, and replace only the cached remote ones.
      final unsyncedTodos = todoDb.rawValues.where((todo) => todo.isPendingSync).toList();
      
      final Map<String, TodoModel> entriesToPut = {};
      
      // Save all synced remote todos
      for (final todo in todos) {
        entriesToPut[todo.id] = todo;
      }
      
      // Put back unsynced todos so they remain visible
      for (final todo in unsyncedTodos) {
        entriesToPut[todo.id] = todo;
      }

      // Execute clear and bulk writes in separate background Isolate via compute transaction
      await todoDb.performTransactionInBackground(
        entriesToPut: entriesToPut,
        keysToDelete: const [],
        clearFirst: true,
      );
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> saveTodo(TodoModel todo) async {
    try {
      await todoDb.saveValue(todo.id, todo);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    try {
      await todoDb.deleteValue(id);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<List<SyncAction>> getPendingSyncActions() async {
    try {
      final list = syncQueueDb.getAllValues();
      // Sort by timestamp to ensure they are synced in correct sequential order (First In First Out)
      list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return list;
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> addSyncAction(SyncAction action) async {
    try {
      // If there is already a pending sync action for this todo, let's merge or replace it
      // e.g. if we add then update, we just sync the latest state.
      // For simplicity, we overwrite the previous action for this item.
      await syncQueueDb.saveValue(action.id, action);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> deleteSyncAction(String actionId) async {
    try {
      await syncQueueDb.deleteValue(actionId);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> clearSyncQueue() async {
    try {
      await syncQueueDb.clearBox();
    } catch (e) {
      throw CacheException(e.toString());
    }
  }
}
