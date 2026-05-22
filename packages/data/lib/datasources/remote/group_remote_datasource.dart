import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../models/group_model.dart';

@LazySingleton()
class GroupRemoteDataSource {
  GroupRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _groups =>
      _firestore.collection('groups');

  Future<GroupModel> createGroup(GroupModel group) async {
    final doc = await _groups.add(group.toMap());
    await doc.collection('members').doc(group.adminId).set({
      'fechaUnion': DateTime.now(),
      'addedBy': group.adminId,
    });
    return GroupModel.fromEntity(group.toEntity().copyWith(id: doc.id));
  }

  Future<void> addMember(
    String groupId,
    String userId,
    String addedBy,
  ) async {
    await _groups.doc(groupId).collection('members').doc(userId).set({
      'fechaUnion': DateTime.now(),
      'addedBy': addedBy,
    });
  }

  Future<GroupModel> getGroup(String id) async {
    final doc = await _groups.doc(id).get();
    if (!doc.exists) throw Exception('Grupo no encontrado');
    return GroupModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<GroupModel>> getMyGroups(String userId) async {
    final snapshot = await _groups
        .where('memberIds', arrayContains: userId)
        .get();
    return snapshot.docs
        .map((doc) => GroupModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<GroupModel> updateGroup(GroupModel group) async {
    await _groups.doc(group.id).update(group.toMap());
    return group;
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    final doc = await _groups.doc(groupId).get();
    if (!doc.exists) throw Exception('Grupo no encontrado');
    final data = doc.data()!;
    final members = List<String>.from(data['memberIds'] as List);
    members.remove(userId);
    await _groups.doc(groupId).update({'memberIds': members});
    await doc.reference.collection('members').doc(userId).delete();
  }
}
