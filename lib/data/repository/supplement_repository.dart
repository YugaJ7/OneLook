import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:onelook/data/models/supplement_model.dart';
import 'package:onelook/data/repository/auth_repository.dart';
import 'package:onelook/data/repository/user_collection.dart';

class SupplementRepository extends FirestoreCollection<SupplementModel> {
  SupplementRepository()
      : super(
          name: 'supplements',
          fromMap: SupplementModel.fromMap,
          toMap: (supplement) => supplement.toMap(),
        );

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

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection(name)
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
