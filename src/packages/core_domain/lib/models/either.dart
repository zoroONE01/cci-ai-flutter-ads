/// Represents a value of one of two possible types (a disjoint union)
/// An instance of Either is either an instance of Left or Right
/// Convention: Left is used for failure and Right is used for success
abstract class Either<L, R> {
  const Either();

  /// Returns true if this is a Right value
  bool get isRight;

  /// Returns true if this is a Left value
  bool get isLeft;

  /// Transforms the Right value using the provided function
  Either<L, T> map<T>(T Function(R value) fn);

  /// Transforms the Left value using the provided function
  Either<T, R> mapLeft<T>(T Function(L value) fn);

  /// Transforms the Right value using the provided function that returns an Either
  Either<L, T> flatMap<T>(Either<L, T> Function(R value) fn);

  /// Applies the corresponding function based on whether this is Left or Right
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight);

  /// Gets the Right value or throws an exception if this is a Left
  R getOrThrow();

  /// Gets the Right value or returns the default value if this is a Left
  R getOrElse(R defaultValue);

  /// Gets the Right value or computes it using the provided function if this is a Left
  R getOrElseCompute(R Function(L left) fn);

  /// Gets the Left value or null if this is a Right
  L? getLeftOrNull();

  /// Gets the Right value or null if this is a Left
  R? getRightOrNull();

  /// Executes the provided function if this is a Right value
  void onRight(void Function(R value) fn);

  /// Executes the provided function if this is a Left value
  void onLeft(void Function(L value) fn);
}

/// Represents the left side of Either (typically used for failures)
class Left<L, R> extends Either<L, R> {
  final L value;

  const Left(this.value);

  @override
  bool get isRight => false;

  @override
  bool get isLeft => true;

  @override
  Either<L, T> map<T>(T Function(R value) fn) => Left<L, T>(value);

  @override
  Either<T, R> mapLeft<T>(T Function(L value) fn) => Left<T, R>(fn(value));

  @override
  Either<L, T> flatMap<T>(Either<L, T> Function(R value) fn) =>
      Left<L, T>(value);

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) =>
      onLeft(value);

  @override
  R getOrThrow() =>
      throw Exception('Called getOrThrow on a Left value: $value');

  @override
  R getOrElse(R defaultValue) => defaultValue;

  @override
  R getOrElseCompute(R Function(L left) fn) => fn(value);

  @override
  L? getLeftOrNull() => value;

  @override
  R? getRightOrNull() => null;

  @override
  void onRight(void Function(R value) fn) {
    // Do nothing for Left
  }

  @override
  void onLeft(void Function(L value) fn) => fn(value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Left<L, R> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Left($value)';
}

/// Represents the right side of Either (typically used for success values)
class Right<L, R> extends Either<L, R> {
  final R value;

  const Right(this.value);

  @override
  bool get isRight => true;

  @override
  bool get isLeft => false;

  @override
  Either<L, T> map<T>(T Function(R value) fn) => Right<L, T>(fn(value));

  @override
  Either<T, R> mapLeft<T>(T Function(L value) fn) => Right<T, R>(value);

  @override
  Either<L, T> flatMap<T>(Either<L, T> Function(R value) fn) => fn(value);

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) =>
      onRight(value);

  @override
  R getOrThrow() => value;

  @override
  R getOrElse(R defaultValue) => value;

  @override
  R getOrElseCompute(R Function(L left) fn) => value;

  @override
  L? getLeftOrNull() => null;

  @override
  R? getRightOrNull() => value;

  @override
  void onRight(void Function(R value) fn) => fn(value);

  @override
  void onLeft(void Function(L value) fn) {
    // Do nothing for Right
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Right<L, R> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Right($value)';
}

/// Extension methods for working with Either in async contexts
extension EitherAsync<L, R> on Future<Either<L, R>> {
  /// Maps the Right value in a Future&ltEither&gt
  Future<Either<L, T>> mapAsync<T>(T Function(R value) fn) async {
    final either = await this;
    return either.map(fn);
  }

  /// FlatMaps the Right value in a Future&ltEither&gt
  Future<Either<L, T>> flatMapAsync<T>(
    Either<L, T> Function(R value) fn,
  ) async {
    final either = await this;
    return either.flatMap(fn);
  }

  /// Folds the Future&ltEither&gt with async functions
  Future<T> foldAsync<T>(
    T Function(L left) onLeft,
    T Function(R right) onRight,
  ) async {
    final either = await this;
    return either.fold(onLeft, onRight);
  }
}
