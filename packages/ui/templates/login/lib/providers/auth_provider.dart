import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

final getIt = GetIt.instance;

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isLoading = false,
  });

  final AuthStatus status;
  final UserProfile? user;
  final String? error;
  final bool isLoading;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> checkAuthState() async {
    state = state.copyWith(isLoading: true);
    final useCase = getIt<GetCurrentUserMiddleware>();
    final result = await useCase.execute(const NoParams());
    result.fold(
      (_) => state = const AuthState(status: AuthStatus.unauthenticated),
      (user) => state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ),
    );
  }

  Future<String?> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = getIt<LoginMiddleware>();
    final result = await useCase.execute(
      LoginParams(email: email, password: password),
    );
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return failure.message;
      },
      (user) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
        );
        return null;
      },
    );
  }

  Future<String?> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = getIt<LoginWithGoogleMiddleware>();
    final result = await useCase.execute(const NoParams());
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return failure.message;
      },
      (user) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
        );
        return null;
      },
    );
  }

  Future<String?> register(
    String nombre,
    String email,
    String password,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = getIt<RegisterMiddleware>();
    final result = await useCase.execute(
      RegisterParams(nombre: nombre, email: email, password: password),
    );
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return failure.message;
      },
      (user) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
        );
        return null;
      },
    );
  }

  Future<String?> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = getIt<ForgotPasswordMiddleware>();
    final result = await useCase.execute(
      ForgotPasswordParams(email: email),
    );
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return failure.message;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return null;
      },
    );
  }

  Future<void> logout() async {
    final useCase = getIt<LogoutMiddleware>();
    await useCase.execute(const LogoutParams());
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
