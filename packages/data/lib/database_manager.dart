import 'package:injectable/injectable.dart';
import 'package:sembast/sembast_io.dart';

@LazySingleton()
class DatabaseManager {
  DatabaseManager();

  Database? _database;

  Database get database {
    if (_database == null) {
      throw StateError('Database not initialized. Call init() first.');
    }
    return _database!;
  }

  Future<void> init() async {
    _database = await databaseFactoryIo.openDatabase('cayendario.db');
  }
}
