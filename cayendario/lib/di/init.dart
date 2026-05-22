import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'init.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: r'init',
  asExtension: true,
)
void configureDependencies() {
  getIt.init();
}
