import 'package:data/di/init.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:middleware/di/init.dart';

import 'init.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  asExtension: true,
  externalPackageModulesBefore: [
    ExternalModule(DataPackageModule),
    ExternalModule(MiddlewarePackageModule),
  ],
)
void configureDependencies() {
  getIt.init();
}
