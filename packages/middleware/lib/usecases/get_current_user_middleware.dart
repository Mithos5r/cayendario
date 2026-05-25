import 'dart:async';

import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GetCurrentUserUseCase)
class GetCurrentUserMiddleware extends GetCurrentUserUseCase {
  GetCurrentUserMiddleware({required this.authRepository});

  final AuthRepository authRepository;

  @override
  Future<Either<GetCurrentUserFailure, UserProfile>> execute(NoParams params) {
    return authRepository.getCurrentUser();
  }

  Stream<UserProfile?> authStateChanges() {
    return authRepository.authStateChanges();
  }
}
