import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../models/user_model.dart';

@LazySingleton()
class UserRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> saveUserProfile(UserModel user) async {
    await _users.doc(user.id).set(user.toMap());
  }

  Future<UserModel> getUserById(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<UserModel>> searchUsers(String query) async {
    final snapshot = await _users
        .where('nombre', isGreaterThanOrEqualTo: query)
        .where('nombre', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<Map<String, UserModel>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return {};
    final result = <String, UserModel>{};
    for (var i = 0; i < userIds.length; i += 30) {
      final batch = userIds.sublist(i, (i + 30).clamp(0, userIds.length));
      final snapshot = await _users
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      for (final doc in snapshot.docs) {
        result[doc.id] = UserModel.fromMap(doc.data(), doc.id);
      }
    }
    return result;
  }
}
