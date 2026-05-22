import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:domain/domain.dart';
import 'package:json_annotation/json_annotation.dart';

part 'group_model.g.dart';

@JsonSerializable()
class GroupModel {
  GroupModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.fotoUrl,
    required this.adminId,
    this.memberIds = const [],
    this.color,
    required this.codigoInvitacion,
    required this.fechaCreacion,
  });

  final String id;
  final String nombre;
  final String? descripcion;
  final String? fotoUrl;
  final String adminId;
  final List<String> memberIds;
  final String? color;
  final String codigoInvitacion;
  final DateTime fechaCreacion;

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    return GroupModel(
      id: id,
      nombre: map['nombre'] as String? ?? '',
      descripcion: map['descripcion'] as String?,
      fotoUrl: map['fotoUrl'] as String?,
      adminId: map['adminId'] as String? ?? '',
      memberIds:
          (map['memberIds'] as List<dynamic>?)?.cast<String>() ?? [],
      color: map['color'] as String?,
      codigoInvitacion: map['codigoInvitacion'] as String? ?? '',
      fechaCreacion:
          (map['fechaCreacion'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      if (descripcion != null) 'descripcion': descripcion,
      if (fotoUrl != null) 'fotoUrl': fotoUrl,
      'adminId': adminId,
      'memberIds': memberIds,
      if (color != null) 'color': color,
      'codigoInvitacion': codigoInvitacion,
      'fechaCreacion': fechaCreacion,
    };
  }

  factory GroupModel.fromJson(Map<String, dynamic> json) =>
      _$GroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$GroupModelToJson(this);

  Group toEntity() {
    return Group(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      fotoUrl: fotoUrl,
      adminId: adminId,
      memberIds: memberIds,
      color: color,
      codigoInvitacion: codigoInvitacion,
      fechaCreacion: fechaCreacion,
    );
  }

  factory GroupModel.fromEntity(Group group) {
    return GroupModel(
      id: group.id,
      nombre: group.nombre,
      descripcion: group.descripcion,
      fotoUrl: group.fotoUrl,
      adminId: group.adminId,
      memberIds: group.memberIds,
      color: group.color,
      codigoInvitacion: group.codigoInvitacion,
      fechaCreacion: group.fechaCreacion,
    );
  }
}
