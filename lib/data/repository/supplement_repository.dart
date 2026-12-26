import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import '../models/supplement_model.dart';

class SupplementRepository {
  final _firestore = FirebaseFirestore.instance;

  // Adds a supplement to the user's supplement collection.
  Future<void> addSupplement(String userId, SupplementModel supplement) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('supplements')
        .add(supplement.toMap());
  }

  // Fetch only supplements that are still active (endDate >= today)
  Future<List<Map<String, dynamic>>> getActiveSupplements() async {
    final userId = Get.find<AuthRepository>().currentUserId;
    if (userId == null) throw Exception("User not logged in");

    final today = DateTime.now();
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('supplements')
        .where('endDate', isGreaterThanOrEqualTo: today.toIso8601String())
        .get();

    final supplements = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      try {
        supplements.add({
          'supplement': SupplementModel.fromMap(doc.data()),
          'docId': doc.id,
        });
      } catch (e) {
        // One unreadable document shouldn't hide all the others.
        log("Skipping supplement ${doc.id}: $e");
      }
    }
    return supplements;
  }

  // Each update rewrites the whole tracking list, so the next one must not read
  // it until the previous one has been issued.
  Future<void> _lastIssued = Future.value();

  // Update the status of supplement
  Future<void> updateTracking(
      String docId, int index, String doseKey, bool newValue) async {
    final issued = _lastIssued
        .then((_) => _issueTrackingUpdate(docId, index, doseKey, newValue));
    _lastIssued = issued.then((_) {}, onError: (_) {});
    await (await issued).confirmed;
  }

  // Returns once the write is issued. Offline, `confirmed` stays pending, so
  // it's wrapped in a record to keep it from being awaited here.
  Future<({Future<void> confirmed})> _issueTrackingUpdate(
      String docId, int index, String doseKey, bool newValue) async {
    final userId = Get.find<AuthRepository>().currentUserId;
    if (userId == null) throw Exception("User not logged in");

    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('supplements')
        .doc(docId);
    final data = (await docRef.get()).data();
    if (data == null) throw Exception("Supplement $docId does not exist");

    final tracking = [
      for (final day in data['tracking'] as List) Map<String, bool>.from(day)
    ];
    if (index >= tracking.length) {
      throw Exception("Supplement $docId has no day $index");
    }

    final updated = [
      for (int i = 0; i < tracking.length; i++)
        i == index ? {...tracking[i], doseKey: newValue} : tracking[i]
    ];
    return (confirmed: docRef.update({'tracking': updated}));
  }
}
