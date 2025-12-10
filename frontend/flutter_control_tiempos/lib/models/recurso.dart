class Recurso {
  final String codigo; // CAMBIO: String
  final String nombre;
  final String unidad;
  final bool estaActivo;

  Recurso({required this.codigo, required this.nombre, required this.unidad, required this.estaActivo});

  factory Recurso.fromJson(Map<String, dynamic> json) {
    return Recurso(
      codigo: json['codigo']?.toString() ?? '', // Convertir a string seguro
      nombre: json['nombre'] ?? '',
      unidad: json['unidad'] ?? '',
      estaActivo: json['estaActivo'] ?? false,
    );
  }
}