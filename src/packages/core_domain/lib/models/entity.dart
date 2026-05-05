import 'package:equatable/equatable.dart';

/// Base class for all domain entities
/// Entities are domain objects that have a unique identity
abstract class Entity extends Equatable {
  const Entity();

  @override
  bool? get stringify => true;
}

/// Base class for entities with an ID
abstract class EntityWithId<T> extends Entity {
  final T id;

  const EntityWithId({required this.id});

  @override
  List<Object?> get props => [id];
}
