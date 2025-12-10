class LoginResponse {
  final String mensaje;
  final String cedula;
  final String nombre;
  final String cargo;
  final String area;
  final String rol;

  LoginResponse({
    required this.mensaje,
    required this.cedula,
    required this.nombre,
    required this.cargo,
    required this.area,
    required this.rol,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      mensaje: json['mensaje'] ?? '',
      cedula: json['cedula'] ?? '',
      nombre: json['nombre'] ?? '',
      cargo: json['cargo'] ?? '',
      area: json['area'] ?? '',
      rol: json['rol'] ?? '',
    );
  }
}