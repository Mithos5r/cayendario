import 'package:injectable/injectable.dart';
import 'package:sembast/sembast.dart';

import '../../database_manager.dart';
import '../../models/event_model.dart';

@LazySingleton()
class EventLocalDataSource {
  EventLocalDataSource({required this.databaseManager});

  final DatabaseManager databaseManager;

  Database get _database => databaseManager.database;

  static const _storeName = 'events';
  StoreRef<String, Map<String, Object?>> get _store =>
      stringMapStoreFactory.store(_storeName);

  Future<void> cacheEvents(List<EventModel> events) async {
    await _store.delete(_database);
    for (final event in events) {
      await _store.record(event.id).put(
        _database,
        event.toMap().cast<String, Object?>(),
      );
    }
  }

  Future<List<EventModel>> getCachedEvents() async {
    final records = await _store.find(_database);
    return records
        .map((record) =>
            EventModel.fromMap(record.value.cast<String, dynamic>(), record.key))
        .toList();
  }

  Future<EventModel?> getCachedEvent(String id) async {
    final record = await _store.record(id).get(_database);
    if (record == null) return null;
    return EventModel.fromMap(record.cast<String, dynamic>(), id);
  }

  Future<void> cacheEvent(EventModel event) async {
    await _store.record(event.id).put(
      _database,
      event.toMap().cast<String, Object?>(),
    );
  }

  Future<void> deleteCachedEvent(String id) async {
    await _store.record(id).delete(_database);
  }

  Future<void> clear() async {
    await _store.delete(_database);
  }
}
