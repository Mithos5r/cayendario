// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupModel _$GroupModelFromJson(Map<String, dynamic> json) => GroupModel(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  descripcion: json['descripcion'] as String?,
  fotoUrl: json['fotoUrl'] as String?,
  adminId: json['adminId'] as String,
  memberIds:
      (json['memberIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  color: json['color'] as String?,
  codigoInvitacion: json['codigoInvitacion'] as String,
  fechaCreacion: DateTime.parse(json['fechaCreacion'] as String),
);

Map<String, dynamic> _$GroupModelToJson(GroupModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'descripcion': instance.descripcion,
      'fotoUrl': instance.fotoUrl,
      'adminId': instance.adminId,
      'memberIds': instance.memberIds,
      'color': instance.color,
      'codigoInvitacion': instance.codigoInvitacion,
      'fechaCreacion': instance.fechaCreacion.toIso8601String(),
    };
