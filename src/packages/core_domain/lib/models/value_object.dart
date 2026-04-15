import 'package:equatable/equatable.dart';

/// Base class for all value objects in the domain layer
/// Value objects are immutable objects that are defined by their attributes
abstract class ValueObject<T> extends Equatable {
  final T value;

  const ValueObject(this.value);

  @override
  List<Object?> get props => [value];

  @override
  bool? get stringify => true;

  @override
  String toString() => value.toString();
}
