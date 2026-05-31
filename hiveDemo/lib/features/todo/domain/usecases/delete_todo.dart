import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';

class DeleteTodoUseCase implements UseCase<String, String> {
  final TodoRepository repository;

  DeleteTodoUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(String params) async {
    return await repository.deleteTodo(params);
  }
}
