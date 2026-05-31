import 'package:hive_demo/core/errors/failures.dart';
import 'package:hive_demo/core/usecase/usecase.dart';
import 'package:hive_demo/features/todo/domain/repositories/todo_repository.dart';

class SyncPendingTodosUseCase implements UseCase<void, NoParams> {
  final TodoRepository repository;

  SyncPendingTodosUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.syncPendingTodos();
  }
}
