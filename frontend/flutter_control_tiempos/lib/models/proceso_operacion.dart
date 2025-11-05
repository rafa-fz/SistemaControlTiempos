import 'empleado.dart';
import 'orden_produccion.dart';

class ProcesoOperacion {
  final int idLog; // ID de 10 dígitos (4000000001-4999999999)
  final int idOrden;
  final String cedulaEmpleado;
  final int duracionSegundos;
  final DateTime inicio;
  final DateTime fin;
  final String? observaciones;

  // Datos relacionados (opcionales)
  final OrdenProduccion? orden;
  final Empleado? empleado;

  ProcesoOperacion({
    required this.idLog,
    required this.idOrden,
    required this.cedulaEmpleado,
    required this.duracionSegundos,
    required this.inicio,
    required this.fin,
    this.observaciones,
    this.orden,
    this.empleado,
  });

  factory ProcesoOperacion.fromJson(Map<String, dynamic> json) {
    return ProcesoOperacion(
      idLog: json['id_log'] as int,
      idOrden: json['id_orden'] as int,
      cedulaEmpleado: json['cedula_empleado'] as String,
      duracionSegundos: json['duracion_segundos'] as int,
      inicio: DateTime.parse(json['inicio'] as String),
      fin: DateTime.parse(json['fin'] as String),
      observaciones: json['observaciones'] as String?,
      orden: json['orden'] != null
          ? OrdenProduccion.fromJson(json['orden'] as Map<String, dynamic>)
          : null,
      empleado: json['empleado'] != null
          ? Empleado.fromJson(json['empleado'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_log': idLog,
      'id_orden': idOrden,
      'cedula_empleado': cedulaEmpleado,
      'duracion_segundos': duracionSegundos,
      'inicio': inicio.toIso8601String(),
      'fin': fin.toIso8601String(),
      'observaciones': observaciones,
    };
  }

  /// Obtener duración en horas
  double get duracionHoras => duracionSegundos / 3600.0;

  /// Obtener duración en minutos
  double get duracionMinutos => duracionSegundos / 60.0;

  /// Formato de duración legible (Ejemplo: "2h 30m")
  String get duracionFormateada {
    final horas = duracionSegundos ~/ 3600;
    final minutos = (duracionSegundos % 3600) ~/ 60;

    if (horas > 0) {
      return '${horas}h ${minutos}m';
    } else {
      return '${minutos}m';
    }
  }
}
