import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:onelook/data/repository/auth_repository.dart';

/// Read and write access to one kind of the signed-in user's documents.
abstract interface class UserCollection<T> {
  /// Emits the documents now and after every change, also while offline.
  Stream<List<T>> watch();

  /// Creates the document when [id] is empty, and replaces it otherwise.
  Future<void> save(String id, T item);

  Future<void> delete(String id);
}

/// A subcollection of `users/{uid}`.
class FirestoreCollection<T> implements UserCollection<T> {
  final String name;
  final T Function(String id, Map<String, dynamic> data) fromMap;
  final Map<String, dynamic> Function(T item) toMap;

  /// Narrows what [watch] reads.
  final Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> collection)? query;

  const FirestoreCollection({
    required this.name,
    required this.fromMap,
    required this.toMap,
    this.query,
  });

  CollectionReference<Map<String, dynamic>> get _collection {
    final userId = Get.find<AuthRepository>().currentUserId;
    if (userId == null) throw StateError('No user is signed in');
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection(name);
  }

  @override
  Stream<List<T>> watch() {
    final collection = _collection;
    return (query?.call(collection) ?? collection)
        .snapshots()
        .map((snapshot) => [
              for (final doc in snapshot.docs) ..._read(doc.id, doc.data()),
            ]);
  }

  // One unreadable document shouldn't hide all the others.
  List<T> _read(String id, Map<String, dynamic> data) {
    try {
      return [fromMap(id, data)];
    } catch (e) {
      log('Skipping $name/$id: $e');
      return const [];
    }
  }

  @override
  Future<void> save(String id, T item) =>
      _collection.doc(id.isEmpty ? null : id).set(toMap(item));

  @override
  Future<void> delete(String id) => _collection.doc(id).delete();
}
