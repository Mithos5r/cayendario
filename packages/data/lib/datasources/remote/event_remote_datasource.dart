import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../models/event_model.dart';

@LazySingleton()
class EventRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  Future<List<String>> _expandGroupIdsToUserIds(List<String> groupIds) async {
    if (groupIds.isEmpty) return [];
    final userIds = <String>{};
    for (final gid in groupIds) {
      final doc = await _firestore.collection('groups').doc(gid).get();
      if (doc.exists) {
        final memberIds = List<String>.from(doc.data()!['memberIds'] ?? []);
        userIds.addAll(memberIds);
      }
    }
    return userIds.toList();
  }

  Future<EventModel> createEvent(EventModel event) async {
    final expandedUserIds = await _expandGroupIdsToUserIds(event.invitedGroupIds);
    final merged = <String>{...event.invitedUserIds, ...expandedUserIds};
    if (event.creadorId.isNotEmpty) merged.remove(event.creadorId);
    final map = event.toMap();
    map['invitedUserIds'] = merged.toList();
    final doc = await _events.add(map);
    return EventModel.fromEntity(
      event.toEntity().copyWith(id: doc.id, invitedUserIds: merged.toList()),
    );
  }

  Future<EventModel> getEvent(String id) async {
    final doc = await _events.doc(id).get();
    if (!doc.exists) throw Exception('Evento no encontrado');
    return EventModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<EventModel>> getUpcomingEvents(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekLater = today.add(const Duration(days: 7));
    return getEventsForUser(userId, startDate: today, endDate: weekLater);
  }

  Future<List<EventModel>> getEventsForUser(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query<Map<String, dynamic>> _applyDateFilter(Query<Map<String, dynamic>> query) {
      if (startDate != null) {
        query = query.where('fecha', isGreaterThanOrEqualTo: startDate);
      }
      if (endDate != null) {
        query = query.where('fecha', isLessThan: endDate);
      }
      return query;
    }

    final events = <EventModel>{};

    final createdByFecha = await _applyDateFilter(
      _events.where('creadorId', isEqualTo: userId),
    ).get();
    for (final doc in createdByFecha.docs) {
      events.add(EventModel.fromMap(doc.data(), doc.id));
    }

    final invitedByFecha = await _applyDateFilter(
      _events.where('invitedUserIds', arrayContains: userId),
    ).get();
    for (final doc in invitedByFecha.docs) {
      events.add(EventModel.fromMap(doc.data(), doc.id));
    }

    if (startDate != null) {
      final createdByFechaFin = await _events
          .where('creadorId', isEqualTo: userId)
          .where('fechaFin', isGreaterThanOrEqualTo: startDate)
          .get();
      for (final doc in createdByFechaFin.docs) {
        final model = EventModel.fromMap(doc.data(), doc.id);
        if (model.fecha.isBefore(startDate)) {
          events.add(model);
        }
      }

      final invitedByFechaFin = await _events
          .where('invitedUserIds', arrayContains: userId)
          .where('fechaFin', isGreaterThanOrEqualTo: startDate)
          .get();
      for (final doc in invitedByFechaFin.docs) {
        final model = EventModel.fromMap(doc.data(), doc.id);
        if (model.fecha.isBefore(startDate)) {
          events.add(model);
        }
      }
    }

    return events.toList();
  }

  Future<List<EventModel>> getEventsByMonth(
    String userId,
    int year,
    int month,
  ) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return getEventsForUser(userId, startDate: start, endDate: end);
  }

  Future<EventModel> updateEvent(EventModel event) async {
    final expandedUserIds = await _expandGroupIdsToUserIds(event.invitedGroupIds);
    final merged = <String>{...event.invitedUserIds, ...expandedUserIds};
    if (event.creadorId.isNotEmpty) merged.remove(event.creadorId);
    final map = event.toMap();
    map['invitedUserIds'] = merged.toList();
    await _events.doc(event.id).update(map);
    return EventModel.fromEntity(
      event.toEntity().copyWith(invitedUserIds: merged.toList()),
    );
  }

  Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
  }

  Future<void> updateInvitationStatus(
    String eventId,
    String userId,
    String status,
  ) async {
    await _events.doc(eventId).collection('invitedUsers').doc(userId).set({
      'estado': status,
    });
  }
}
