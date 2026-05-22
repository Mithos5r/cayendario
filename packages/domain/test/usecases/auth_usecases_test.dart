import 'package:test/test.dart';

import 'package:cool_bedrock/cool_bedrock.dart';
import 'package:domain/domain.dart';

void main() {
  group('AuthUseCase Params', () {
    group('LoginParams', () {
      test('isValid when email and password are not empty', () {
        final params = LoginParams(email: 'test@test.com', password: '123456');
        expect(params.isValid, true);
      });

      test('isNotValid when email is empty', () {
        final params = LoginParams(email: '', password: '123456');
        expect(params.isNotValid, true);
      });

      test('isNotValid when password is empty', () {
        final params = LoginParams(email: 'test@test.com', password: '');
        expect(params.isNotValid, true);
      });

      test('isNotValid when both are empty', () {
        final params = LoginParams(email: '', password: '');
        expect(params.isNotValid, true);
      });
    });

    group('RegisterParams', () {
      test('isValid when all fields are not empty', () {
        final params = RegisterParams(
          nombre: 'Juan',
          email: 'test@test.com',
          password: '123456',
        );
        expect(params.isValid, true);
      });

      test('isNotValid when nombre is empty', () {
        final params = RegisterParams(
          nombre: '',
          email: 'test@test.com',
          password: '123456',
        );
        expect(params.isNotValid, true);
      });

      test('isNotValid when email is empty', () {
        final params = RegisterParams(
          nombre: 'Juan',
          email: '',
          password: '123456',
        );
        expect(params.isNotValid, true);
      });
    });

    group('LogoutParams', () {
      test('always valid', () {
        const params = LogoutParams();
        expect(params.isValid, true);
      });
    });

    group('NoParams', () {
      test('always valid', () {
        const params = NoParams();
        expect(params.isValid, true);
      });
    });
  });

  group('AuthFailures', () {
    test('InvalidCredentialsFailure has message', () {
      final failure = InvalidCredentialsFailure();
      expect(failure.message, isNotNull);
    });

    test('AuthFailure is sealed', () {
      final failure = InvalidCredentialsFailure();
      expect(failure, isA<AuthFailure>());
    });
  });
}
