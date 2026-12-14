import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('GroupUseCase Params', () {
    group('CreateGroupParams', () {
      test('isValid when nombre is not empty', () {
        final params = CreateGroupParams(
          nombre: 'Amigos',
        );
        expect(params.isValid, true);
      });

      test('isNotValid when nombre is empty', () {
        final params = CreateGroupParams(
          nombre: '',
        );
        expect(params.isNotValid, true);
      });

      test('adminId defaults to empty', () {
        final params = CreateGroupParams(
          nombre: 'Amigos',
        );
        expect(params.adminId, '');
      });
    });

    group('GetMyGroupsParams', () {
      test('isValid is always true', () {
        final params = GetMyGroupsParams();
        expect(params.isValid, true);
      });
    });

    group('GetGroupParams', () {
      test('isValid when groupId is not empty', () {
        final params = GetGroupParams(groupId: '1');
        expect(params.isValid, true);
      });

      test('isNotValid when groupId is empty', () {
        final params = GetGroupParams(groupId: '');
        expect(params.isNotValid, true);
      });
    });

    group('InviteToGroupParams', () {
      test('isValid when groupId and userEmail are not empty', () {
        final params = InviteToGroupParams(
          groupId: '1',
          userEmail: 'test@test.com',
        );
        expect(params.isValid, true);
      });

      test('isNotValid when groupId is empty', () {
        final params = InviteToGroupParams(
          groupId: '',
          userEmail: 'test@test.com',
        );
        expect(params.isNotValid, true);
      });

      test('isValid when userEmail is empty', () {
        final params = InviteToGroupParams(
          groupId: '1',
          userEmail: '',
        );
        expect(params.isValid, true);
      });
    });

    group('LeaveGroupParams', () {
      test('isValid when groupId is not empty', () {
        final params = LeaveGroupParams(
          groupId: '1',
        );
        expect(params.isValid, true);
      });

      test('isNotValid when groupId is empty', () {
        final params = LeaveGroupParams(
          groupId: '',
        );
        expect(params.isNotValid, true);
      });

      test('userId defaults to empty', () {
        final params = LeaveGroupParams(
          groupId: '1',
        );
        expect(params.userId, '');
      });
    });
  });
}
