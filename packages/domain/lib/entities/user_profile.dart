import 'package:cool_bedrock/cool_bedrock.dart';

class UserProfile extends Entity {
  const UserProfile({
    required this.id,
    required this.email,
    required this.nombre,
    this.fotoUrl,
  });

  final String id;
  final String email;
  final String nombre;
  final String? fotoUrl;

  UserProfile copyWith({
    String? id,
    String? email,
    String? nombre,
    String? fotoUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }

  @override
  List<Object?> get props => [id, email, nombre, fotoUrl];
}
