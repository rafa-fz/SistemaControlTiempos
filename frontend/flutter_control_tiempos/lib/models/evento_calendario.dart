class EventoCalendario {
  final int id;
  final String titulo; // Ej: "OP #500 - Troquelado"
  final String descripcion; // Ej: "Caja 20x20 (Juan Perez)"
  final DateTime fecha;
  final String nombreSupervisor;

  EventoCalendario({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.fecha,
    required this.nombreSupervisor,
  });

  factory EventoCalendario.fromJson(Map<String, dynamic> json) {
    return EventoCalendario(
      id: json['id'] ?? 0,
      titulo: json['titulo'] ?? 'Sin título',
      descripcion: json['descripcion'] ?? '',
      fecha: DateTime.parse(json['fecha']),
      nombreSupervisor: json['nombreSupervisor'] ?? '',
    );
  }
}
