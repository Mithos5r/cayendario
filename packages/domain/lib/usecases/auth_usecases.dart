import 'package:cool_bedrock/cool_bedrock.dart';

import '../entities/user_profile.dart';

sealed class AuthFailure extends Failure {
  const AuthFailure({super.message});

  @override
  List<Object?> get props => [message];
}

final class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure() : super(message: 'Credenciales inválidas');
}

final class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure() : super(message: 'Usuario no encontrado');
}

final class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure() : super(message: 'Email ya registrado');
}

final class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure() : super(message: 'Contraseña débil');
}

class LoginParams extends Params {
  const LoginParams({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  bool get isValid => email.isNotEmpty && password.isNotEmpty;

  @override
  List<Object?> get props => [email, password];
}

class LoginUseCase extends UseCase<UserProfile, LoginParams, AuthFailure> {
  const LoginUseCase();

  @override
  AuthFailure onInvalidParams() => const InvalidCredentialsFailure();

  @override
  Future<Either<AuthFailure, UserProfile>> execute(LoginParams params) {
    throw UnimplementedError();
  }
}

class RegisterParams extends Params {
  const RegisterParams({
    required this.nombre,
    required this.email,
    required this.password,
  });

  final String nombre;
  final String email;
  final String password;

  @override
  bool get isValid =>
      nombre.isNotEmpty && email.isNotEmpty && password.isNotEmpty;

  @override
  List<Object?> get props => [nombre, email, password];
}

class RegisterUseCase extends UseCase<UserProfile, RegisterParams, AuthFailure> {
  const RegisterUseCase();

  @override
  AuthFailure onInvalidParams() => const InvalidCredentialsFailure();

  @override
  Future<Either<AuthFailure, UserProfile>> execute(RegisterParams params) {
    throw UnimplementedError();
  }
}

class LogoutParams extends Params {
  const LogoutParams();

  @override
  bool get isValid => true;

  @override
  List<Object?> get props => [];
}

final class LogoutFailure extends Failure {
  const LogoutFailure() : super(message: 'Error al cerrar sesión');

  @override
  List<Object?> get props => [message];
}

class LogoutUseCase extends UseCase<UserProfile, LogoutParams, LogoutFailure> {
  const LogoutUseCase();

  @override
  LogoutFailure onInvalidParams() => const LogoutFailure();

  @override
  Future<Either<LogoutFailure, UserProfile>> execute(LogoutParams params) {
    throw UnimplementedError();
  }
}

final class GetCurrentUserFailure extends Failure {
  const GetCurrentUserFailure() : super(message: 'No hay sesión activa');

  @override
  List<Object?> get props => [message];
}

class GetCurrentUserUseCase
    extends UseCase<UserProfile, NoParams, GetCurrentUserFailure> {
  const GetCurrentUserUseCase();

  @override
  GetCurrentUserFailure onInvalidParams() => const GetCurrentUserFailure();

  @override
  Future<Either<GetCurrentUserFailure, UserProfile>> execute(
    NoParams params,
  ) {
    throw UnimplementedError();
  }
}
