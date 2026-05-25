import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoginUseCase)
class LoginMiddleware extends LoginUseCase {
  LoginMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<AuthFailure, UserProfile>> execute(LoginParams params) {
    return authRepository.login(params.email, params.password);
  }
}
