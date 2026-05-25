import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UploadPhotoUseCase)
class UploadPhotoMiddleware extends UploadPhotoUseCase {
  UploadPhotoMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<UploadPhotoFailure, UserProfile>> execute(
    UploadPhotoParams params,
  ) async {
    try {
      final userResult = await authRepository.getCurrentUser();
      return userResult.fold(
        (failure) => Left(const UploadPhotoFailure()),
        (user) async {
          final url = await _uploadToStorage(params.imagePath);
          final updated = user.copyWith(fotoUrl: url);
          return Right(updated);
        },
      );
    } catch (e) {
      return Left(const UploadPhotoFailure());
    }
  }

  Future<String> _uploadToStorage(String imagePath) async {
    throw UnimplementedError('Firebase Storage not yet configured');
  }
}
