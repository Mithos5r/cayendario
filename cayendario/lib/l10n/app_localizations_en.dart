// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'Cayendario';

  @override
  String get welcome => 'Welcome';

  @override
  String get share_events_with_friends => 'Share events with your friends';

  @override
  String get continue_with_google => 'Continue with Google';

  @override
  String get or_use_email_password => 'Or use email and password';

  @override
  String get sign_in => 'Sign In';

  @override
  String get sign_up => 'Sign Up';

  @override
  String get create_account => 'Create Account';

  @override
  String get forgot_password => 'Forgot Password';

  @override
  String get send_reset_link => 'Send Reset Link';

  @override
  String get back_to_sign_in => 'Back to Sign In';

  @override
  String get already_have_account => 'Already have an account? Sign In';

  @override
  String get dont_have_account => 'Don\'t have an account? Sign Up';

  @override
  String get check_your_email => 'Check your email';

  @override
  String get sign_out => 'Sign Out';

  @override
  String get enter_your_email =>
      'Enter your email and we\'ll send you a reset link';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirm_password => 'Confirm Password';

  @override
  String get name => 'Name';

  @override
  String get email_hint => 'your@email.com';

  @override
  String get password_hint => 'Your password';

  @override
  String get name_hint => 'Your full name';

  @override
  String get upcoming_events => 'Upcoming Events';

  @override
  String get your_groups => 'Your Groups';

  @override
  String get no_upcoming_events => 'No upcoming events';

  @override
  String get no_groups_yet => 'You don\'t have any groups yet';

  @override
  String get create_group => 'Create group';

  @override
  String get create_event => 'Create event';

  @override
  String get view_all => 'View all';

  @override
  String get next_7_days => 'Next 7 days';

  @override
  String get no_events_this_day => 'No events this day';

  @override
  String get more_details => 'More details →';

  @override
  String get all_day => 'All day';

  @override
  String get add_event => 'Add event';

  @override
  String get calendar => 'Calendar';

  @override
  String get groups => 'Groups';

  @override
  String get invite_members => 'Invite members';

  @override
  String get leave_group => 'Leave group';

  @override
  String get copy_code => 'Copy code';

  @override
  String get invitation_code => 'Invitation code';

  @override
  String get members => 'Members';

  @override
  String member_count(int count) {
    return '$count members';
  }

  @override
  String get create_new_group => 'Create new group';

  @override
  String get group_name_hint => 'Group name';

  @override
  String get group_description_hint => 'Description (optional)';

  @override
  String get invite_by_email => 'Invite by email';

  @override
  String get send_invitation => 'Send invitation';

  @override
  String get leave_group_confirmation =>
      'Are you sure you want to leave this group?';

  @override
  String get copied_to_clipboard => 'Copied to clipboard';

  @override
  String get event_name => 'Event name';

  @override
  String get description => 'Description';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get location => 'Location';

  @override
  String get color => 'Color';

  @override
  String get more_options => 'More options';

  @override
  String get has_end_date => 'Has end date?';

  @override
  String get notify_before => 'Notify before';

  @override
  String get create_event_title => 'Create event';

  @override
  String get save_changes => 'Save changes';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get back => 'Back';

  @override
  String get invite_people => 'Invite people';

  @override
  String get invite_groups => 'Invite groups';

  @override
  String get minutes => 'minutes';

  @override
  String get minute => 'minute';

  @override
  String get event_name_required => 'Event name is required';

  @override
  String get date_required => 'Date is required';

  @override
  String get end_date => 'End date';

  @override
  String get event_created => 'Event created successfully';

  @override
  String get event_updated => 'Event updated successfully';

  @override
  String get event_deleted => 'Event deleted successfully';

  @override
  String get invitation_responded => 'Invitation updated';

  @override
  String get profile => 'Profile';

  @override
  String get edit_profile => 'Edit profile';

  @override
  String get about => 'About';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get version => 'Version';

  @override
  String get are_you_sure => 'Are you sure?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get take_photo => 'Take photo';

  @override
  String get choose_from_gallery => 'Choose from gallery';

  @override
  String get change_photo => 'Change photo';

  @override
  String get profile_updated => 'Profile updated';

  @override
  String get logout_confirmation => 'Are you sure you want to sign out?';

  @override
  String get logout => 'Logout';

  @override
  String get event_invitation_title => 'Event invitation';

  @override
  String event_invitation_body(String name, String event) {
    return '$name invited you to $event';
  }

  @override
  String get event_reminder_title => 'Event reminder';

  @override
  String event_reminder_body(String event, int minutes) {
    return '$event starts in $minutes minutes';
  }

  @override
  String get group_invitation_title => 'Group invitation';

  @override
  String group_invitation_body(String name, String group) {
    return '$name invited you to join $group';
  }

  @override
  String get event_updated_title => 'Event updated';

  @override
  String event_updated_body(String event, String name) {
    return '$event has been updated by $name';
  }

  @override
  String get error => 'Error';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Close';

  @override
  String get search => 'Search';

  @override
  String get no_results => 'No results';

  @override
  String get unknown_error => 'Something went wrong. Please try again.';

  @override
  String get no_internet => 'No internet connection';
}
