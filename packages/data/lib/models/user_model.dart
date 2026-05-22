import 'package:domain/domain.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  UserModel({
    required this.id,
    required this.email,
    required this.nombre,
    this.fotoUrl,
  });

  final String id;
  final String email;
  final String nombre;
  final String? fotoUrl;

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
      fotoUrl: map['fotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nombre': nombre,
      if (fotoUrl != null) 'fotoUrl': fotoUrl,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserProfile toEntity() {
    return UserProfile(
      id: id,
      email: email,
      nombre: nombre,
      fotoUrl: fotoUrl,
    );
  }

  factory UserModel.fromEntity(UserProfile user) {
    return UserModel(
      id: user.id,
      email: user.email,
      nombre: user.nombre,
      fotoUrl: user.fotoUrl,
    );
  }
}
