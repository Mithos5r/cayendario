import 'package:data/data.dart';
import 'package:domain/domain.dart';

class EventMapper {
  Event toEntity(EventModel model) => model.toEntity();
  EventModel toModel(Event entity) => EventModel.fromEntity(entity);
}
