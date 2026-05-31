import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:hive_demo/core/network/network_info.dart';
import 'package:hive_demo/core/services/hive_database_service.dart';
import 'package:hive_demo/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:hive_demo/features/todo/data/datasources/todo_remote_datasource.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';
import 'package:hive_demo/features/todo/data/models/sync_action.dart';
import 'package:hive_demo/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';
import 'package:hive_demo/features/todo/domain/usecases/get_todos.dart';
import 'package:hive_demo/features/todo/domain/usecases/add_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/update_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/delete_todo.dart';
import 'package:hive_demo/features/todo/domain/usecases/sync_pending_todos.dart';
import 'package:hive_demo/features/todo/presentation/bloc/todo_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Todo
  // Bloc
  sl.registerFactory(
    () => TodoBloc(
      getTodosUseCase: sl(),
      addTodoUseCase: sl(),
      updateTodoUseCase: sl(),
      deleteTodoUseCase: sl(),
      syncPendingTodosUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTodosUseCase(sl()));
  sl.registerLazySingleton(() => AddTodoUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTodoUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTodoUseCase(sl()));
  sl.registerLazySingleton(() => SyncPendingTodosUseCase(sl()));

  // Repository
  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<TodoLocalDataSource>(
    () => TodoLocalDataSourceImpl(
      todoDb: sl(),
      syncQueueDb: sl(),
    ),
  );

  //! Core / Database services
  sl.registerLazySingleton<HiveDatabaseService<TodoModel>>(
    () => HiveDatabaseServiceImpl(sl()),
  );
  sl.registerLazySingleton<HiveDatabaseService<SyncAction>>(
    () => HiveDatabaseServiceImpl(sl()),
  );
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  //! External
  sl.registerLazySingleton(() => http.Client());

  // Pre-opened Hive boxes are registered directly
  final todoBox = await Hive.openBox<TodoModel>('todo_box');
  final syncQueueBox = await Hive.openBox<SyncAction>('sync_queue_box');

  sl.registerLazySingleton<Box<TodoModel>>(() => todoBox);
  sl.registerLazySingleton<Box<SyncAction>>(() => syncQueueBox);
}
