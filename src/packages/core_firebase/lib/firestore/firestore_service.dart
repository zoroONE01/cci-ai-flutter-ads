import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:core/utils/logger.dart';

/// Firebase Firestore service
///
/// Provides database operations with Cloud Firestore
class FirestoreService {
  FirestoreService({firestore.FirebaseFirestore? firestoreInstance})
      : _firestore = firestoreInstance ?? firestore.FirebaseFirestore.instance;
  final firestore.FirebaseFirestore _firestore;

  /// Get collection reference
  firestore.CollectionReference<Map<String, dynamic>> collection(String path) =>
      _firestore.collection(path);

  /// Get document reference
  firestore.DocumentReference<Map<String, dynamic>> document(String path) =>
      _firestore.doc(path);

  /// Get document
  Future<firestore.DocumentSnapshot<Map<String, dynamic>>> getDocument(
    String path,
  ) async {
    try {
      return await _firestore.doc(path).get();
    } on Exception catch (e) {
      logger.error('Failed to get document: $path', e);
      rethrow;
    }
  }

  /// Get collection
  Future<firestore.QuerySnapshot<Map<String, dynamic>>> getCollection(
    String path,
  ) async {
    try {
      return await _firestore.collection(path).get();
    } on Exception catch (e) {
      logger.error('Failed to get collection: $path', e);
      rethrow;
    }
  }

  /// Set document
  Future<void> setDocument(
    String path,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    try {
      await _firestore.doc(path).set(
            data,
            firestore.SetOptions(merge: merge),
          );
      logger.debug('Document set: $path');
    } on Exception catch (e) {
      logger.error('Failed to set document: $path', e);
      rethrow;
    }
  }

  /// Update document
  Future<void> updateDocument(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.doc(path).update(data);
      logger.debug('Document updated: $path');
    } on Exception catch (e) {
      logger.error('Failed to update document: $path', e);
      rethrow;
    }
  }

  /// Delete document
  Future<void> deleteDocument(String path) async {
    try {
      await _firestore.doc(path).delete();
      logger.debug('Document deleted: $path');
    } on Exception catch (e) {
      logger.error('Failed to delete document: $path', e);
      rethrow;
    }
  }

  /// Add document to collection
  Future<firestore.DocumentReference<Map<String, dynamic>>> addDocument(
    String collectionPath,
    Map<String, dynamic> data,
  ) async {
    try {
      final docRef = await _firestore.collection(collectionPath).add(data);
      logger.debug('Document added to collection: $collectionPath');
      return docRef;
    } on Exception catch (e) {
      logger.error(
        'Failed to add document to collection: $collectionPath',
        e,
      );
      rethrow;
    }
  }

  /// Query collection
  firestore.Query<Map<String, dynamic>> query(
    String collectionPath, {
    Object? field,
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    List<Object?>? arrayContainsAny,
    List<Object?>? whereIn,
    List<Object?>? whereNotIn,
    bool? isNull,
  }) {
    var query = _firestore.collection(collectionPath)
        as firestore.Query<Map<String, dynamic>>;

    if (field != null) {
      query = query.where(
        field,
        isEqualTo: isEqualTo,
        isNotEqualTo: isNotEqualTo,
        isLessThan: isLessThan,
        isLessThanOrEqualTo: isLessThanOrEqualTo,
        isGreaterThan: isGreaterThan,
        isGreaterThanOrEqualTo: isGreaterThanOrEqualTo,
        arrayContains: arrayContains,
        arrayContainsAny: arrayContainsAny,
        whereIn: whereIn,
        whereNotIn: whereNotIn,
        isNull: isNull,
      );
    }

    return query;
  }

  /// Stream document
  Stream<firestore.DocumentSnapshot<Map<String, dynamic>>> streamDocument(
    String path,
  ) =>
      _firestore.doc(path).snapshots();

  /// Stream collection
  Stream<firestore.QuerySnapshot<Map<String, dynamic>>> streamCollection(
    String path,
  ) =>
      _firestore.collection(path).snapshots();

  /// Batch write
  firestore.WriteBatch batch() => _firestore.batch();

  /// Run transaction
  Future<T> runTransaction<T>(
    firestore.TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      return await _firestore.runTransaction(
        transactionHandler,
        timeout: timeout,
      );
    } on Exception catch (e) {
      logger.error('Failed to run transaction', e);
      rethrow;
    }
  }

  /// Enable network
  Future<void> enableNetwork() async {
    try {
      await _firestore.enableNetwork();
      logger.debug('Network enabled');
    } on Exception catch (e) {
      logger.error('Failed to enable network', e);
    }
  }

  /// Disable network
  Future<void> disableNetwork() async {
    try {
      await _firestore.disableNetwork();
      logger.debug('Network disabled');
    } on Exception catch (e) {
      logger.error('Failed to disable network', e);
    }
  }

  /// Clear persistence
  Future<void> clearPersistence() async {
    try {
      await _firestore.clearPersistence();
      logger.debug('Persistence cleared');
    } on Exception catch (e) {
      logger.error('Failed to clear persistence', e);
    }
  }

  /// Terminate
  Future<void> terminate() async {
    try {
      await _firestore.terminate();
      logger.debug('Firestore terminated');
    } on Exception catch (e) {
      logger.error('Failed to terminate Firestore', e);
    }
  }

  /// Wait for pending writes
  Future<void> waitForPendingWrites() async {
    try {
      await _firestore.waitForPendingWrites();
      logger.debug('Pending writes completed');
    } on Exception catch (e) {
      logger.error('Failed to wait for pending writes', e);
    }
  }
}
