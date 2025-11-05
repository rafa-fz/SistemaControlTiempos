import 'enums.dart';

class OrdenProduccion {
  final int idOrden; // ID de 10 dígitos (1000000001-9999999999)
  final String numeroOrden;
  final String nombreOrden;
  final String? descripcion;
  final String nombreProducto;
  final AreaProduccion areaProduccion;
  final int cantidad;
  final EstadoOrden estado;
  final PrioridadOrden prioridad;
  final DateTime? fechaLimite;
  final DateTime creado;
  final DateTime actualizado;

  OrdenProduccion({
    required this.idOrden,
    required this.numeroOrden,
    required this.nombreOrden,
    this.descripcion,
    required this.nombreProducto,
    required this.areaProduccion,
    required this.cantidad,
    required this.estado,
    required this.prioridad,
    this.fechaLimite,
    required this.creado,
    required this.actualizado,
  });

  factory OrdenProduccion.fromJson(Map<String, dynamic> json) {
    return OrdenProduccion(
      idOrden: json['id_orden'] as int,
      numeroOrden: json['numero_orden'] as String,
      nombreOrden: json['nombre_orden'] as String,
      descripcion: json['descripcion'] as String?,
      nombreProducto: json['nombre_producto'] as String,
      areaProduccion: AreaProduccion.fromString(
        json['area_produccion'] as String,
      ),
      cantidad: json['cantidad'] as int,
      estado: EstadoOrden.fromString(json['estado'] as String),
      prioridad: PrioridadOrden.fromString(json['prioridad'] as String),
      fechaLimite: json['fecha_limite'] != null
          ? DateTime.parse(json['fecha_limite'] as String)
          : null,
      creado: DateTime.parse(json['creado'] as String),
      actualizado: DateTime.parse(json['actualizado'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_orden': idOrden,
      'numero_orden': numeroOrden,
      'nombre_orden': nombreOrden,
      'descripcion': descripcion,
      'nombre_producto': nombreProducto,
      'area_produccion': areaProduccion.valor,
      'cantidad': cantidad,
      'estado': estado.valor,
      'prioridad': prioridad.valor,
      'fecha_limite': fechaLimite?.toIso8601String(),
      'creado': creado.toIso8601String(),
      'actualizado': actualizado.toIso8601String(),
    };
  }

  /// Verificar si la orden está vencida
  bool get estaVencida {
    if (fechaLimite == null) return false;
    return DateTime.now().isAfter(fechaLimite!);
  }

  /// Verificar si la orden está próxima a vencer (menos de 24 horas)
  bool get esUrgente {
    if (fechaLimite == null) return false;
    final diferencia = fechaLimite!.difference(DateTime.now());
    return diferencia.inHours < 24 && diferencia.inHours > 0;
  }

  /// Obtener días restantes
  int? get diasRestantes {
    if (fechaLimite == null) return null;
    final diferencia = fechaLimite!.difference(DateTime.now());
    return diferencia.inDays;
  }

  OrdenProduccion copyWith({
    int? idOrden,
    String? numeroOrden,
    String? nombreOrden,
    String? descripcion,
    String? nombreProducto,
    AreaProduccion? areaProduccion,
    int? cantidad,
    EstadoOrden? estado,
    PrioridadOrden? prioridad,
    DateTime? fechaLimite,
    DateTime? creado,
    DateTime? actualizado,
  }) {
    return OrdenProduccion(
      idOrden: idOrden ?? this.idOrden,
      numeroOrden: numeroOrden ?? this.numeroOrden,
      nombreOrden: nombreOrden ?? this.nombreOrden,
      descripcion: descripcion ?? this.descripcion,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      areaProduccion: areaProduccion ?? this.areaProduccion,
      cantidad: cantidad ?? this.cantidad,
      estado: estado ?? this.estado,
      prioridad: prioridad ?? this.prioridad,
      fechaLimite: fechaLimite ?? this.fechaLimite,
      creado: creado ?? this.creado,
      actualizado: actualizado ?? this.actualizado,
    );
  }
}
