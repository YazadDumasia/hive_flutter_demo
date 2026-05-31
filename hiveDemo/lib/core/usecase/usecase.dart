import 'package:equatable/equatable.dart';
import 'package:hive_demo/core/errors/failures.dart';

// Wait! To keep dependencies minimal and perfectly robust, we can either use standard dartz/fpdart,
// or we can write our own simple Either class! Using our own custom Either class is actually incredibly clean,
// highly performant, and guarantees 0 version mismatches! Let's write a simple Either class inside this file or use it directly.
// Let's implement a clean, lightweight Either class that perfectly mimics functional error handling.

abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}

// Simple and robust implementation of Either for functional error handling in Clean Architecture.
abstract class Either<L, R> {
  const Either();

  B fold<B>(B Function(L l) ifLeft, B Function(R r) ifRight);

  bool get isLeft => fold((_) => true, (_) => false);
  bool get isRight => fold((_) => false, (_) => true);
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);

  @override
  B fold<B>(B Function(L l) ifLeft, B Function(R r) ifRight) => ifLeft(value);
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);

  @override
  B fold<B>(B Function(L l) ifLeft, B Function(R r) ifRight) => ifRight(value);
}
