import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ForgotPasswordUseCase)
class ForgotPasswordMiddleware extends ForgotPasswordUseCase {
  ForgotPasswordMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<ForgotPasswordFailure, UserProfile>> execute(
    ForgotPasswordParams params,
  ) {
    return authRepository.sendPasswordResetEmail(params.email);
  }
}
