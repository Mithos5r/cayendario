import 'dart:async';

import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart' hide Group;
import 'package:injectable/injectable.dart';

import '../datasources/remote/auth_remote_datasource.dart';

@LazySingleton()
class AuthRepository {
  AuthRepository({required this.remoteDataSource});

  final AuthRemoteDataSource remoteDataSource;

  Future<Either<AuthFailure, UserProfile>> login(
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signInWithEmail(email, password);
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
