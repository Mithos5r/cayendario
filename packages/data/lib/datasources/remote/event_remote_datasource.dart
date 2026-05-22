import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../models/event_model.dart';

@LazySingleton()
class EventRemoteDataSource {
  EventRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  Future<EventModel> createEvent(EventModel event) async {
    final doc = await _events.add(event.toMap());
    return EventModel.fromEntity(event.toEntity().copyWith(id: doc.id));
  }

  Future<EventModel> getEvent(String id) async {
    final doc = await _events.doc(id).get();
    if (!doc.exists) throw Exception('Evento no encontrado');
    return EventModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<EventModel>> getUpcomingEvents(String userId) async {
    final now = DateTime.now();
    final weekLater = now.add(const Duration(days: 7));
    final snapshot = await _events
        .where('fecha', isGreaterThanOrEqualTo: now)
        .where('fecha', isLessThanOrEqualTo: weekLater)
        .get();
    return snapshot.docs
        .map((doc) => EventModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<EventModel>> getEventsForUser(String userId) async {
    final created = await _events
        .where('creadorId', isEqualTo: userId)
        .get();
    final invited = await _events
        .where('invitedUserIds', arrayContains: userId)
        .get();
    final events = <EventModel>{};
    for (final doc in created.docs) {
      events.add(EventModel.fromMap(doc.data(), doc.id));
    }
    for (final doc in invited.docs) {
      events.add(EventModel.fromMap(doc.data(), doc.id));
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
    final snapshot = await _events
        .where('fecha', isGreaterThanOrEqualTo: start)
        .where('fecha', isLessThan: end)
        .get();
    return snapshot.docs
        .map((doc) => EventModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<EventModel> updateEvent(EventModel event) async {
    await _events.doc(event.id).update(event.toMap());
    return event;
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
