import 'empleado.dart';

class LoginResponse {
  final bool exito;
  final String mensaje;
  final String? token;
  final Empleado? empleado;

  LoginResponse({
    required this.exito,
    required this.mensaje,
    this.token,
    this.empleado,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      exito: json['exito'] as bool,
      mensaje: json['mensaje'] as String,
      token: json['token'] as String?,
      empleado: json['empleado'] != null
          ? Empleado.fromJson(json['empleado'] as Map<String, dynamic>)
          : null,
    );
  }
}
