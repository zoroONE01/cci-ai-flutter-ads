import '../failures/failures.dart';
import '../models/either.dart';

/// Base interface for all use cases in the domain layer
/// Use cases encapsulate business logic and represent a single action
/// Returns Either&lt;Failure, Success&gt; for proper error handling
abstract class UseCase<Result, Params> {
  /// Execute the use case with the given parameters
  Future<Either<Failure, Result>> call(Params params);
}

/// Use case that doesn't require any parameters
abstract class NoParamsUseCase<Result> {
  /// Execute the use case without parameters
  Future<Either<Failure, Result>> call();
}

/// Use case that returns a stream
abstract class StreamUseCase<Result, Params> {
  /// Execute the use case and return a stream
  Stream<Either<Failure, Result>> call(Params params);
}

abstract class NoParamsStreamUseCase<Result> {
  /// Execute the use case and return a stream
  Stream<Either<Failure, Result>> call();
}

/// Marker class for use cases that don't need parameters
class NoParams {
  const NoParams();
}
