import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UpdateProfileUseCase)
class UpdateProfileMiddleware extends UpdateProfileUseCase {
  UpdateProfileMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<UpdateProfileFailure, UserProfile>> execute(
    UpdateProfileParams params,
  ) async {
    try {
      final user = await authRepository.getCurrentUser();
      return user.fold(
        (failure) => Left(
          const UpdateProfileFailure(),
        ),
        (user) async {
          final updated = user.copyWith(nombre: params.nombre, fotoUrl: params.fotoUrl);
          return Right(updated);
        },
      );
    } catch (e) {
      return Left(const UpdateProfileFailure());
    }
  }
}
