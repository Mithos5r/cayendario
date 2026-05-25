import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../models/fcm_token_model.dart';

@LazySingleton()
class NotificationRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tokens =>
      _firestore.collection('fcm_tokens');

  Future<void> saveFcmToken(String userId, String token, String platform) async {
    final existing = await _tokens
        .where('token', isEqualTo: token)
        .get();
    if (existing.docs.isNotEmpty) {
      await existing.docs.first.reference.update({
        'userId': userId,
        'platform': platform,
        'updatedAt': DateTime.now(),
      });
    } else {
      await _tokens.add({
        'userId': userId,
        'token': token,
        'platform': platform,
        'updatedAt': DateTime.now(),
      });
    }
  }

  Future<void> removeFcmToken(String token) async {
    final existing = await _tokens
        .where('token', isEqualTo: token)
        .get();
    for (final doc in existing.docs) {
      await doc.reference.delete();
    }
  }

  Future<List<FcmTokenModel>> getTokensForUsers(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    final snapshot = await _tokens
        .where('userId', whereIn: userIds)
        .get();
    return snapshot.docs
        .map((doc) => FcmTokenModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<FcmTokenModel>> getAllTokensForUser(String userId) async {
    final snapshot = await _tokens
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs
        .map((doc) => FcmTokenModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> removeAllFcmTokensForUser(String userId) async {
    final snapshot = await _tokens
        .where('userId', isEqualTo: userId)
        .get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
