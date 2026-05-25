import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoginWithGoogleUseCase)
class LoginWithGoogleMiddleware extends LoginWithGoogleUseCase {
  LoginWithGoogleMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<AuthFailure, UserProfile>> execute(NoParams params) {
    return authRepository.loginWithGoogle();
  }
}
