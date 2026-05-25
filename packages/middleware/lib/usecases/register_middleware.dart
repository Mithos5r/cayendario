import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RegisterUseCase)
class RegisterMiddleware extends RegisterUseCase {
  RegisterMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<AuthFailure, UserProfile>> execute(RegisterParams params) {
    return authRepository.register(params.nombre, params.email, params.password);
  }
}
