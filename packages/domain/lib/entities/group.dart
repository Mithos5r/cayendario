import 'package:cool_bedrock/cool_bedrock.dart';

class Group extends Entity {
  const Group({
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

  Group copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? fotoUrl,
    String? adminId,
    List<String>? memberIds,
    String? color,
    String? codigoInvitacion,
    DateTime? fechaCreacion,
  }) {
    return Group(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      adminId: adminId ?? this.adminId,
      memberIds: memberIds ?? this.memberIds,
      color: color ?? this.color,
      codigoInvitacion: codigoInvitacion ?? this.codigoInvitacion,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nombre,
    descripcion,
    fotoUrl,
    adminId,
    memberIds,
    color,
    codigoInvitacion,
    fechaCreacion,
  ];
}

class GroupList extends Entity {
  const GroupList(this.groups);

  final List<Group> groups;

  @override
  List<Object?> get props => [groups];
}
