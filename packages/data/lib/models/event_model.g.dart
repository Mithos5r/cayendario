// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventModel _$EventModelFromJson(Map<String, dynamic> json) => EventModel(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  descripcion: json['descripcion'] as String?,
  fecha: DateTime.parse(json['fecha'] as String),
  hora: json['hora'] == null ? null : DateTime.parse(json['hora'] as String),
  creadorId: json['creadorId'] as String,
  invitedUserIds:
      (json['invitedUserIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  invitedGroupIds:
      (json['invitedGroupIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  ubicacion: json['ubicacion'] as String?,
  color: json['color'] as String?,
  fechaFin: json['fechaFin'] == null
      ? null
      : DateTime.parse(json['fechaFin'] as String),
  todoElDia: json['todoElDia'] as bool? ?? false,
  notificarAntes: (json['notificarAntes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$EventModelToJson(EventModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'descripcion': instance.descripcion,
      'fecha': instance.fecha.toIso8601String(),
      'hora': instance.hora?.toIso8601String(),
      'creadorId': instance.creadorId,
      'invitedUserIds': instance.invitedUserIds,
      'invitedGroupIds': instance.invitedGroupIds,
      'ubicacion': instance.ubicacion,
      'color': instance.color,
      'fechaFin': instance.fechaFin?.toIso8601String(),
      'todoElDia': instance.todoElDia,
      'notificarAntes': instance.notificarAntes,
    };
