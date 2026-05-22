import 'package:injectable/injectable.dart';
import 'package:sembast/sembast.dart';

import '../../database_manager.dart';
import '../../models/group_model.dart';

@LazySingleton()
class GroupLocalDataSource {
  GroupLocalDataSource({required this.databaseManager});

  final DatabaseManager databaseManager;

  Database get _database => databaseManager.database;

  static const _storeName = 'groups';
  StoreRef<String, Map<String, Object?>> get _store =>
      stringMapStoreFactory.store(_storeName);

  Future<void> cacheGroups(List<GroupModel> groups) async {
    await _store.delete(_database);
    for (final group in groups) {
      await _store.record(group.id).put(
        _database,
        group.toMap().cast<String, Object?>(),
      );
    }
  }

  Future<List<GroupModel>> getCachedGroups() async {
    final records = await _store.find(_database);
    return records
        .map((record) =>
            GroupModel.fromMap(record.value.cast<String, dynamic>(), record.key))
        .toList();
  }

  Future<GroupModel?> getCachedGroup(String id) async {
    final record = await _store.record(id).get(_database);
    if (record == null) return null;
    return GroupModel.fromMap(record.cast<String, dynamic>(), id);
  }

  Future<void> cacheGroup(GroupModel group) async {
    await _store.record(group.id).put(
      _database,
      group.toMap().cast<String, Object?>(),
    );
  }

  Future<void> clear() async {
    await _store.delete(_database);
  }
}
