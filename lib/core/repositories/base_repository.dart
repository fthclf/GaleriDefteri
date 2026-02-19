import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Abstract base repository providing common CRUD operations
/// T represents the entity type, ID represents the identifier type
abstract class BaseRepository<T, ID> {
  /// Retrieves all entities for the current gallery
  Future<Either<Failure, List<T>>> getAll();

  /// Retrieves a specific entity by its ID
  Future<Either<Failure, T?>> getById(ID id);

  /// Creates a new entity
  Future<Either<Failure, T>> create(T entity);

  /// Updates an existing entity
  Future<Either<Failure, T>> update(T entity);

  /// Deletes an entity by its ID
  Future<Either<Failure, void>> delete(ID id);

  /// Watches for real-time changes to all entities
  Stream<Either<Failure, List<T>>> watchAll();

  /// Watches for real-time changes to a specific entity
  Stream<Either<Failure, T?>> watchById(ID id);

  /// Checks if an entity exists by its ID
  Future<Either<Failure, bool>> exists(ID id);

  /// Gets the count of all entities
  Future<Either<Failure, int>> count();
}