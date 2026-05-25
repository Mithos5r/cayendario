import 'package:cool_bedrock/cool_bedrock.dart' hide Group;
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../reminder_scheduler.dart';

@LazySingleton(as: LogoutUseCase)
class LogoutMiddleware extends LogoutUseCase {
  LogoutMiddleware({
    required this.authRepository,
    required this.notificationRepository,
    required this.reminderScheduler,
  });

  final AuthRepository authRepository;
  final NotificationRepository notificationRepository;
  final ReminderScheduler reminderScheduler;

  @override
  Future<Either<LogoutFailure, UserProfile>> execute(LogoutParams params) async {
    String? userId;
    final userResult = await authRepository.getCurrentUser();
    userResult.fold(
      (_) => null,
      (user) => userId = user.id,
    );

    if (userId != null) {
      await notificationRepository.removeAllFcmTokensForUser(userId!);
    }
    await reminderScheduler.cancelAll();

    return authRepository.logout();
  }
}