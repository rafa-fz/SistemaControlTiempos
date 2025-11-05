import 'enums.dart';

class Empleado {
  final String cedula;
  final String nombreCompleto;
  final AreaProduccion area;
  final String? cargo;
  final List<RolEmpleado> roles;
  final bool activo;
  final DateTime? ultimoAcceso;
  final DateTime creado;

  Empleado({
    required this.cedula,
    required this.nombreCompleto,
    required this.area,
    this.cargo,
    this.roles = const [],
    this.activo = true,
    this.ultimoAcceso,
    required this.creado,
  });

  /// Crear desde JSON (respuesta del API)
  factory Empleado.fromJson(Map<String, dynamic> json) {
    return Empleado(
      cedula: json['cedula'] as String,
      nombreCompleto: json['nombre_completo'] as String,
      area: AreaProduccion.fromString(json['area'] as String),
      cargo: json['cargo'] as String?,
      roles:
          (json['roles'] as List<dynamic>?)
              ?.map((r) => RolEmpleado.fromString(r as String))
              .toList() ??
          [],
      activo: json['activo'] as bool? ?? true,
      ultimoAcceso: json['ultimo_acceso'] != null
          ? DateTime.parse(json['ultimo_acceso'] as String)
          : null,
      creado: DateTime.parse(json['creado'] as String),
    );
  }

  /// Convertir a JSON (para enviar al API)
  Map<String, dynamic> toJson() {
    return {
      'cedula': cedula,
      'nombre_completo': nombreCompleto,
      'area': area.valor,
      'cargo': cargo,
      'roles': roles.map((r) => r.valor).toList(),
      'activo': activo,
      'ultimo_acceso': ultimoAcceso?.toIso8601String(),
      'creado': creado.toIso8601String(),
    };
  }

  /// Verificar si tiene un rol específico
  bool tieneRol(RolEmpleado rol) {
    return roles.contains(rol);
  }

  /// Verificar si es supervisor o administrador
  bool esSupervisorOAdmin() {
    return tieneRol(RolEmpleado.supervisor) ||
        tieneRol(RolEmpleado.administrador);
  }

  /// Copia con modificaciones
  Empleado copyWith({
    String? cedula,
    String? nombreCompleto,
    AreaProduccion? area,
    String? cargo,
    List<RolEmpleado>? roles,
    bool? activo,
    DateTime? ultimoAcceso,
    DateTime? creado,
  }) {
    return Empleado(
      cedula: cedula ?? this.cedula,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      area: area ?? this.area,
      cargo: cargo ?? this.cargo,
      roles: roles ?? this.roles,
      activo: activo ?? this.activo,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
      creado: creado ?? this.creado,
    );
  }
}
