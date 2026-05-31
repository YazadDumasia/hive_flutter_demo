import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos({bool forceRefresh = false});
  Future<Either<Failure, Todo>> addTodo(Todo todo);
  Future<Either<Failure, Todo>> updateTodo(Todo todo);
  Future<Either<Failure, String>> deleteTodo(String id);
  Future<Either<Failure, void>> syncPendingTodos();
}
