import 'orden_produccion.dart';
import 'empleado.dart';

class Asignacion {
  final int idAsignacion;
  final int idOrden;
  final String cedulaOperario;
  final String cedulaSupervisor;
  final DateTime fechaAsignacion;
  final String? actividad;
  final bool activa;

  // Datos relacionados (opcionales)
  final OrdenProduccion? orden;
  final Empleado? nombreOperario;
  final Empleado? supervisor;

  Asignacion({
    required this.idAsignacion,
    required this.idOrden,
    required this.cedulaOperario,
    required this.cedulaSupervisor,
    required this.fechaAsignacion,
    this.actividad,
    this.activa = true,
    this.orden,
    this.nombreOperario,
    this.supervisor,
  });

  factory Asignacion.fromJson(Map<String, dynamic> json) {
    return Asignacion(
      idAsignacion: json['id_asignacion'] as int,
      idOrden: json['id_orden'] as int,
      cedulaOperario: json['cedulaOperario'] as String,
      cedulaSupervisor: json['cedula_supervisor'] as String,
      fechaAsignacion: DateTime.parse(json['fecha_asignacion'] as String),
      actividad: json['actividad'],
      activa: json['activa'] as bool? ?? true,
      orden: json['orden'] != null
          ? OrdenProduccion.fromJson(json['orden'] as Map<String, dynamic>)
          : null,
      nombreOperario: json['nombreOperario'],
      supervisor: json['supervisor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_asignacion': idAsignacion,
      'id_orden': idOrden,
      'CedulaOperario': cedulaOperario,
      'cedula_supervisor': cedulaSupervisor,
      'fecha_asignacion': fechaAsignacion,
      'actividad': actividad,
      'activa': activa,
    };
  }
}
