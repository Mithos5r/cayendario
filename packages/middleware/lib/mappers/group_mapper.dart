import 'package:data/data.dart';
import 'package:domain/domain.dart';

class GroupMapper {
  Group toEntity(GroupModel model) => model.toEntity();
  GroupModel toModel(Group entity) => GroupModel.fromEntity(entity);
}
