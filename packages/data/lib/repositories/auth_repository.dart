import 'dart:async';

import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/remote/auth_remote_datasource.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

@LazySingleton()
class AuthRepository {
  AuthRepository({
    required this.remoteDataSource,
    required this.userRemoteDataSource,
  });

  final AuthRemoteDataSource remoteDataSource;
  final UserRemoteDataSource userRemoteDataSource;

  Future<Either<AuthFailure, UserProfile>> login(
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signInWithEmail(email, password);
      await userRemoteDataSource.saveUserProfile(user);
      return Right(user.toEntity());
    } on FirebaseAuthException catch (e) {
      return Left(_mapAuthError(e));
    } catch (e) {
      return Left(const InvalidCredentialsFailure());
    }
  }

  Future<Either<AuthFailure, UserProfile>> loginWithGoogle() async {
    try {
      final user = await remoteDataSource.signInWithGoogle();
      await userRemoteDataSource.saveUserProfile(user);
      return Right(user.toEntity());
    } on FirebaseAuthException catch (e) {
      return Left(_mapAuthError(e));
    } catch (e) {
      return Left(const InvalidCredentialsFailure());
    }
  }

  Future<Either<AuthFailure, UserProfile>> register(
    String nombre,
    String email,
    String password,
  ) async {
    try {
      final user =
          await remoteDataSource.registerWithEmail(email, password, nombre);
      await userRemoteDataSource.saveUserProfile(user);
      return Right(user.toEntity());
    } on FirebaseAuthException catch (e) {
      return Left(_mapAuthError(e));
    } catch (e) {
      return Left(const InvalidCredentialsFailure());
    }
  }

  Future<Either<ForgotPasswordFailure, UserProfile>> sendPasswordResetEmail(
    String email,
  ) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return Right(
        const UserProfile(id: '', email: '', nombre: ''),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return Left(const UserNotFoundForResetFailure());
      }
      return Left(const SendResetEmailFailure());
    } catch (e) {
      return Left(const SendResetEmailFailure());
    }
  }

  Future<Either<LogoutFailure, UserProfile>> logout() async {
    try {
      await remoteDataSource.signOut();
      return Right(
        const UserProfile(id: '', email: '', nombre: ''),
      );
    } catch (e) {
      return Left(const LogoutFailure());
    }
  }

  Future<Either<GetCurrentUserFailure, UserProfile>> getCurrentUser() async {
    try {
      final user = remoteDataSource.getCurrentUser();
      if (user == null) {
        return Left(const GetCurrentUserFailure());
      }
      return Right(user.toEntity());
    } catch (e) {
      return Left(const GetCurrentUserFailure());
    }
  }

  Future<Either<GetCurrentUserFailure, UserProfile>> updateProfile({
    required String nombre,
    String? fotoUrl,
  }) async {
    try {
      final userResult = await getCurrentUser();
      return userResult.fold(
        (failure) => Left(const GetCurrentUserFailure()),
        (user) async {
          final updated = user.copyWith(nombre: nombre, fotoUrl: fotoUrl);
          final model = UserModel.fromEntity(updated);
          await userRemoteDataSource.saveUserProfile(model);
          await remoteDataSource.updateProfileInAuth(nombre, fotoUrl);
          return Right(updated);
        },
      );
    } catch (e) {
      return Left(const GetCurrentUserFailure());
    }
  }

  Stream<UserProfile?> authStateChanges() {
    return remoteDataSource.authStateChanges().map((user) {
      if (user == null) return null;
      return user.toEntity();
    });
  }

  AuthFailure _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const UserNotFoundFailure();
      case 'wrong-password':
      case 'invalid-credential':
        return const InvalidCredentialsFailure();
      case 'email-already-in-use':
        return const EmailAlreadyInUseFailure();
      case 'weak-password':
        return const WeakPasswordFailure();
      default:
        return const InvalidCredentialsFailure();
    }
  }
}
