// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:data/database_manager.dart' as _i33;
import 'package:data/datasources/local/event_local_datasource.dart' as _i520;
import 'package:data/datasources/local/group_local_datasource.dart' as _i903;
import 'package:data/datasources/remote/auth_remote_datasource.dart' as _i954;
import 'package:data/datasources/remote/event_remote_datasource.dart' as _i547;
import 'package:data/datasources/remote/group_remote_datasource.dart' as _i821;
import 'package:data/datasources/remote/notification_remote_datasource.dart'
    as _i688;
import 'package:data/datasources/remote/user_remote_datasource.dart' as _i813;
import 'package:data/repositories/auth_repository.dart' as _i187;
import 'package:data/repositories/event_repository.dart' as _i1009;
import 'package:data/repositories/group_repository.dart' as _i594;
import 'package:data/repositories/notification_repository.dart' as _i1044;
import 'package:data/repositories/user_repository.dart' as _i228;
import 'package:injectable/injectable.dart' as _i526;

class DataPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i33.DatabaseManager>(() => _i33.DatabaseManager());
    gh.lazySingleton<_i954.AuthRemoteDataSource>(
        () => _i954.AuthRemoteDataSource());
    gh.lazySingleton<_i547.EventRemoteDataSource>(
        () => _i547.EventRemoteDataSource());
    gh.lazySingleton<_i821.GroupRemoteDataSource>(
        () => _i821.GroupRemoteDataSource());
    gh.lazySingleton<_i688.NotificationRemoteDataSource>(
        () => _i688.NotificationRemoteDataSource());
    gh.lazySingleton<_i813.UserRemoteDataSource>(
        () => _i813.UserRemoteDataSource());
    gh.lazySingleton<_i520.EventLocalDataSource>(() =>
        _i520.EventLocalDataSource(
            databaseManager: gh<_i33.DatabaseManager>()));
    gh.lazySingleton<_i903.GroupLocalDataSource>(() =>
        _i903.GroupLocalDataSource(
            databaseManager: gh<_i33.DatabaseManager>()));
    gh.lazySingleton<_i1044.NotificationRepository>(() =>
        _i1044.NotificationRepository(
            remoteDataSource: gh<_i688.NotificationRemoteDataSource>()));
    gh.lazySingleton<_i228.UserRepository>(() => _i228.UserRepository(
        remoteDataSource: gh<_i813.UserRemoteDataSource>()));
    gh.lazySingleton<_i594.GroupRepository>(() => _i594.GroupRepository(
          remoteDataSource: gh<_i821.GroupRemoteDataSource>(),
          localDataSource: gh<_i903.GroupLocalDataSource>(),
        ));
    gh.lazySingleton<_i1009.EventRepository>(() => _i1009.EventRepository(
          remoteDataSource: gh<_i547.EventRemoteDataSource>(),
          localDataSource: gh<_i520.EventLocalDataSource>(),
        ));
    gh.lazySingleton<_i187.AuthRepository>(() => _i187.AuthRepository(
          remoteDataSource: gh<_i954.AuthRemoteDataSource>(),
          userRemoteDataSource: gh<_i813.UserRemoteDataSource>(),
        ));
  }
}
