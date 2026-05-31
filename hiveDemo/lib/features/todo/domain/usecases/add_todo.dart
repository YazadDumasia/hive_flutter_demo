import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';

class AddTodoUseCase implements UseCase<Todo, Todo> {
  final TodoRepository repository;

  AddTodoUseCase(this.repository);

  @override
  Future<Either<Failure, Todo>> call(Todo params) async {
    return await repository.addTodo(params);
  }
}
