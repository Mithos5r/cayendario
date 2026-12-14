// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:data/data.dart' as _i437;
import 'package:domain/domain.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:middleware/reminder_scheduler.dart' as _i1069;
import 'package:middleware/usecases/accept_event_invitation_middleware.dart'
    as _i87;
import 'package:middleware/usecases/create_event_middleware.dart' as _i415;
import 'package:middleware/usecases/create_group_middleware.dart' as _i635;
import 'package:middleware/usecases/delete_event_middleware.dart' as _i463;
import 'package:middleware/usecases/forgot_password_middleware.dart' as _i356;
import 'package:middleware/usecases/get_calendar_events_middleware.dart'
    as _i351;
import 'package:middleware/usecases/get_current_user_middleware.dart' as _i234;
import 'package:middleware/usecases/get_event_by_id_middleware.dart' as _i943;
import 'package:middleware/usecases/get_group_middleware.dart' as _i912;
import 'package:middleware/usecases/get_my_groups_middleware.dart' as _i473;
import 'package:middleware/usecases/get_upcoming_events_middleware.dart'
    as _i659;
import 'package:middleware/usecases/get_users_by_ids_middleware.dart' as _i91;
import 'package:middleware/usecases/invite_to_group_middleware.dart' as _i150;
import 'package:middleware/usecases/join_group_with_code_middleware.dart'
    as _i640;
import 'package:middleware/usecases/leave_group_middleware.dart' as _i397;
import 'package:middleware/usecases/login_middleware.dart' as _i124;
import 'package:middleware/usecases/login_with_google_middleware.dart' as _i64;
import 'package:middleware/usecases/logout_middleware.dart' as _i119;
import 'package:middleware/usecases/register_middleware.dart' as _i441;
import 'package:middleware/usecases/remove_fcm_token_middleware.dart' as _i339;
import 'package:middleware/usecases/save_fcm_token_middleware.dart' as _i233;
import 'package:middleware/usecases/search_users_middleware.dart' as _i1020;
import 'package:middleware/usecases/update_event_middleware.dart' as _i1063;
import 'package:middleware/usecases/update_group_middleware.dart' as _i841;
import 'package:middleware/usecases/update_profile_middleware.dart' as _i995;
import 'package:middleware/usecases/upload_photo_middleware.dart' as _i406;

class MiddlewarePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i494.GetMyGroupsUseCase>(
        () => _i473.GetMyGroupsMiddleware(
              groupRepository: gh<_i437.GroupRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.RemoveFcmTokenUseCase>(() =>
        _i339.RemoveFcmTokenMiddleware(
            notificationRepository: gh<_i437.NotificationRepository>()));
    gh.lazySingleton<_i494.LeaveGroupUseCase>(() => _i397.LeaveGroupMiddleware(
          groupRepository: gh<_i437.GroupRepository>(),
          authRepository: gh<_i437.AuthRepository>(),
        ));
    gh.lazySingleton<_i494.UpdateEventUseCase>(() =>
        _i1063.UpdateEventMiddleware(
            eventRepository: gh<_i437.EventRepository>()));
    gh.lazySingleton<_i494.InviteToGroupUseCase>(
        () => _i150.InviteToGroupMiddleware(
              groupRepository: gh<_i437.GroupRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.GetGroupUseCase>(() =>
        _i912.GetGroupMiddleware(groupRepository: gh<_i437.GroupRepository>()));
    gh.lazySingleton<_i494.UpdateGroupUseCase>(
        () => _i841.UpdateGroupMiddleware(
              groupRepository: gh<_i437.GroupRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.SaveFcmTokenUseCase>(() =>
        _i233.SaveFcmTokenMiddleware(
            notificationRepository: gh<_i437.NotificationRepository>()));
    gh.lazySingleton<_i494.JoinGroupWithCodeUseCase>(
        () => _i640.JoinGroupWithCodeMiddleware(
              groupRepository: gh<_i437.GroupRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.GetEventByIdUseCase>(() =>
        _i943.GetEventByIdMiddleware(
            eventRepository: gh<_i437.EventRepository>()));
    gh.lazySingleton<_i494.CreateGroupUseCase>(
        () => _i635.CreateGroupMiddleware(
              groupRepository: gh<_i437.GroupRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.SearchUsersUseCase>(() =>
        _i1020.SearchUsersMiddleware(
            userRepository: gh<_i437.UserRepository>()));
    gh.lazySingleton<_i494.RegisterUseCase>(() =>
        _i441.RegisterMiddleware(authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.AcceptEventInvitationUseCase>(
        () => _i87.AcceptEventInvitationMiddleware(
              eventRepository: gh<_i437.EventRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.GetCurrentUserUseCase>(() =>
        _i234.GetCurrentUserMiddleware(
            authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.GetCalendarEventsUseCase>(
        () => _i351.GetCalendarEventsMiddleware(
              eventRepository: gh<_i437.EventRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.LogoutUseCase>(() => _i119.LogoutMiddleware(
          authRepository: gh<_i437.AuthRepository>(),
          notificationRepository: gh<_i437.NotificationRepository>(),
          reminderScheduler: gh<_i1069.ReminderScheduler>(),
        ));
    gh.lazySingleton<_i494.DeleteEventUseCase>(
        () => _i463.DeleteEventMiddleware(
              eventRepository: gh<_i437.EventRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.CreateEventUseCase>(
        () => _i415.CreateEventMiddleware(
              eventRepository: gh<_i437.EventRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.GetUpcomingEventsUseCase>(
        () => _i659.GetUpcomingEventsMiddleware(
              eventRepository: gh<_i437.EventRepository>(),
              authRepository: gh<_i437.AuthRepository>(),
            ));
    gh.lazySingleton<_i494.UpdateProfileUseCase>(() =>
        _i995.UpdateProfileMiddleware(
            authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.UploadPhotoUseCase>(() =>
        _i406.UploadPhotoMiddleware(
            authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.LoginUseCase>(() =>
        _i124.LoginMiddleware(authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.GetUsersByIdsUseCase>(() =>
        _i91.GetUsersByIdsMiddleware(
            userRepository: gh<_i437.UserRepository>()));
    gh.lazySingleton<_i494.LoginWithGoogleUseCase>(() =>
        _i64.LoginWithGoogleMiddleware(
            authRepository: gh<_i437.AuthRepository>()));
    gh.lazySingleton<_i494.ForgotPasswordUseCase>(() =>
        _i356.ForgotPasswordMiddleware(
            authRepository: gh<_i437.AuthRepository>()));
  }
}
