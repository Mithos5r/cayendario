import 'package:cool_bedrock/cool_bedrock.dart';

import 'user_profile.dart';

class UserProfileList extends Entity {
  const UserProfileList(this.users);

  final List<UserProfile> users;

  @override
  List<Object?> get props => [users];
}
