import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';

class GetTodosUseCase implements UseCase<List<Todo>, GetTodosParams> {
  final TodoRepository repository;

  GetTodosUseCase(this.repository);

  @override
  Future<Either<Failure, List<Todo>> > call(GetTodosParams params) async {
    return await repository.getTodos(forceRefresh: params.forceRefresh);
  }
}

class GetTodosParams {
  final bool forceRefresh;
  const GetTodosParams({this.forceRefresh = false});
}
