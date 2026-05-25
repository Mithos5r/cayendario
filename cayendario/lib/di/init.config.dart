// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cayendario/services/reminder_scheduler_impl.dart' as _i715;
import 'package:data/di/init.dart' as _i915;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:middleware/di/init.dart' as _i894;
import 'package:middleware/middleware.dart' as _i1070;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i915.DataPackageModule().init(gh);
    await _i894.MiddlewarePackageModule().init(gh);
    gh.lazySingleton<_i1070.ReminderScheduler>(
      () => _i715.AppReminderScheduler(),
    );
    return this;
  }
}
