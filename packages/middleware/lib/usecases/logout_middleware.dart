import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton()
class LogoutMiddleware extends LogoutUseCase {
  LogoutMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<LogoutFailure, UserProfile>> execute(LogoutParams params) {
    return authRepository.logout();
  }
}
