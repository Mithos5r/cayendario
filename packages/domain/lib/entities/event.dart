import 'package:cool_bedrock/cool_bedrock.dart';

class Event extends Entity {
  const Event({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.fecha,
    this.hora,
    required this.creadorId,
    this.invitedUserIds = const [],
    this.invitedGroupIds = const [],
    this.ubicacion,
    this.color,
    this.fechaFin,
    this.todoElDia = false,
    this.notificarAntes = 0,
  });

  final String id;
  final String nombre;
  final String? descripcion;
  final DateTime fecha;
  final DateTime? hora;
  final String creadorId;
  final List<String> invitedUserIds;
  final List<String> invitedGroupIds;
  final String? ubicacion;
  final String? color;
  final DateTime? fechaFin;
  final bool todoElDia;
  final int notificarAntes;

  Event copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    DateTime? fecha,
    DateTime? hora,
    String? creadorId,
    List<String>? invitedUserIds,
    List<String>? invitedGroupIds,
    String? ubicacion,
    String? color,
    DateTime? fechaFin,
    bool? todoElDia,
    int? notificarAntes,
  }) {
    return Event(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      fecha: fecha ?? this.fecha,
      hora: hora ?? this.hora,
      creadorId: creadorId ?? this.creadorId,
      invitedUserIds: invitedUserIds ?? this.invitedUserIds,
      invitedGroupIds: invitedGroupIds ?? this.invitedGroupIds,
      ubicacion: ubicacion ?? this.ubicacion,
      color: color ?? this.color,
      fechaFin: fechaFin ?? this.fechaFin,
      todoElDia: todoElDia ?? this.todoElDia,
      notificarAntes: notificarAntes ?? this.notificarAntes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nombre,
    descripcion,
    fecha,
    hora,
    creadorId,
    invitedUserIds,
    invitedGroupIds,
    ubicacion,
    color,
    fechaFin,
    todoElDia,
    notificarAntes,
  ];
}

class EventList extends Entity {
  const EventList(this.events);

  final List<Event> events;

  @override
  List<Object?> get props => [events];
}
