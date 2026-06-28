import 'parsers.dart';

class Usuario {
  final int id;
  final String nombre;
  final String email;
  final String rol;
  final bool esPrincipal;
  final bool activo;
  final String creadoEn;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    required this.esPrincipal,
    required this.activo,
    required this.creadoEn,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: intValue(json['id']),
      nombre: stringValue(json['nombre']),
      email: stringValue(json['email']),
      rol: stringValue(json['rol']),
      esPrincipal: boolValue(json['es_principal']),
      activo: boolValue(json['activo']),
      creadoEn: stringValue(json['creado_en']),
    );
  }
}

class LoginResponse {
  final String token;
  final Usuario usuario;

  LoginResponse({required this.token, required this.usuario});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: stringValue(json['token']),
      usuario: Usuario.fromJson(json['usuario'] ?? {}),
    );
  }
}
