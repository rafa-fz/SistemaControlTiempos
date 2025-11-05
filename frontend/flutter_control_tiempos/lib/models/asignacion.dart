import 'orden_produccion.dart';
import 'empleado.dart';

class Asignacion {
  final int idAsignacion; // ID de 10 dígitos (2000000001-2999999999)
  final int idOrden;
  final String cedulaAsignado;
  final String cedulaSupervisor;
  final DateTime fechaAsignacion;
  final String? observaciones;
  final bool activa;

  // Datos relacionados (opcionales)
  final OrdenProduccion? orden;
  final Empleado? empleadoAsignado;
  final Empleado? supervisor;

  Asignacion({
    required this.idAsignacion,
    required this.idOrden,
    required this.cedulaAsignado,
    required this.cedulaSupervisor,
    required this.fechaAsignacion,
    this.observaciones,
    this.activa = true,
    this.orden,
    this.empleadoAsignado,
    this.supervisor,
  });

  factory Asignacion.fromJson(Map<String, dynamic> json) {
    return Asignacion(
      idAsignacion: json['id_asignacion'] as int,
      idOrden: json['id_orden'] as int,
      cedulaAsignado: json['cedula_asignado'] as String,
      cedulaSupervisor: json['cedula_supervisor'] as String,
      fechaAsignacion: DateTime.parse(json['fecha_asignacion'] as String),
      observaciones: json['observaciones'] as String?,
      activa: json['activa'] as bool? ?? true,
      orden: json['orden'] != null
          ? OrdenProduccion.fromJson(json['orden'] as Map<String, dynamic>)
          : null,
      empleadoAsignado: json['empleado_asignado'] != null
          ? Empleado.fromJson(json['empleado_asignado'] as Map<String, dynamic>)
          : null,
      supervisor: json['supervisor'] != null
          ? Empleado.fromJson(json['supervisor'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_asignacion': idAsignacion,
      'id_orden': idOrden,
      'cedula_asignado': cedulaAsignado,
      'cedula_supervisor': cedulaSupervisor,
      'fecha_asignacion': fechaAsignacion.toIso8601String(),
      'observaciones': observaciones,
      'activa': activa,
    };
  }
}
