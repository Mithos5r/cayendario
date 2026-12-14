import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:domain/domain.dart';
import 'package:json_annotation/json_annotation.dart';

part 'event_model.g.dart';

@JsonSerializable()
class EventModel {
  EventModel({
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

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    return EventModel(
      id: id,
      nombre: map['nombre'] as String? ?? '',
      descripcion: map['descripcion'] as String?,
      fecha: (map['fecha'] as Timestamp).toDate(),
      hora: (map['hora'] as Timestamp?)?.toDate(),
      creadorId: map['creadorId'] as String? ?? '',
      invitedUserIds: (map['invitedUserIds'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      invitedGroupIds: (map['invitedGroupIds'] as List<dynamic>?)
              ?.cast<String>() ??
          [],
      ubicacion: map['ubicacion'] as String?,
      color: map['color'] as String?,
      fechaFin: (map['fechaFin'] as Timestamp?)?.toDate(),
      todoElDia: map['todoElDia'] as bool? ?? false,
      notificarAntes: map['notificarAntes'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      if (descripcion != null) 'descripcion': descripcion,
      'fecha': fecha,
      if (hora != null) 'hora': hora,
      'creadorId': creadorId,
      'invitedUserIds': invitedUserIds,
      'invitedGroupIds': invitedGroupIds,
      if (ubicacion != null) 'ubicacion': ubicacion,
      if (color != null) 'color': color,
      if (fechaFin != null) 'fechaFin': fechaFin,
      'todoElDia': todoElDia,
      'notificarAntes': notificarAntes,
    };
  }

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);

  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  Event toEntity() {
    return Event(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      fecha: fecha,
      hora: hora,
      creadorId: creadorId,
      invitedUserIds: invitedUserIds,
      invitedGroupIds: invitedGroupIds,
      ubicacion: ubicacion,
      color: color,
      fechaFin: fechaFin,
      todoElDia: todoElDia,
      notificarAntes: notificarAntes,
    );
  }

  factory EventModel.fromEntity(Event event) {
    return EventModel(
      id: event.id,
      nombre: event.nombre,
      descripcion: event.descripcion,
      fecha: event.fecha,
      hora: event.hora,
      creadorId: event.creadorId,
      invitedUserIds: event.invitedUserIds,
      invitedGroupIds: event.invitedGroupIds,
      ubicacion: event.ubicacion,
      color: event.color,
      fechaFin: event.fechaFin,
      todoElDia: event.todoElDia,
      notificarAntes: event.notificarAntes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
