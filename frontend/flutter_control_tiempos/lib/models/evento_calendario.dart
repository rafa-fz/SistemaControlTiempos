class EventoCalendario {
  final int idAsignacion;
  final String docnumOrden;
  final String actividad;
  final String descripcionProducto;
  final String nombreOperario;
  final String areaOperario;
  final DateTime fecha;
  final String asignadoPor;

  EventoCalendario({
    required this.idAsignacion,
    required this.docnumOrden,
    required this.actividad,
    required this.descripcionProducto,
    required this.nombreOperario,
    required this.areaOperario,
    required this.fecha,
    required this.asignadoPor,
  });

  factory EventoCalendario.fromJson(Map<String, dynamic> json) {
    return EventoCalendario(
      idAsignacion: json['idAsignacion'],
      docnumOrden: json['docnumOrden'],
      actividad: json['actividad'],
      descripcionProducto: json['descripcionProducto'],
      nombreOperario: json['nombreOperario'],
      areaOperario: json['areaOperario'],
      fecha: DateTime.parse(json['fecha']),
      asignadoPor: json['asignadoPor'],
    );
  }
}
