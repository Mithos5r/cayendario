import 'package:data/data.dart';
import 'package:domain/domain.dart';

class UserMapper {
  UserProfile toEntity(UserModel model) => model.toEntity();
  UserModel toModel(UserProfile entity) => UserModel.fromEntity(entity);
}
