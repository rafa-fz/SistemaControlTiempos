class Recurso {
  final String codigo; // CAMBIO: String
  final String nombre;
  final String unidad;
  final bool estaActivo;

  Recurso({
    required this.codigo,
    required this.nombre,
    required this.unidad,
    required this.estaActivo,
  });

  factory Recurso.fromJson(Map<String, dynamic> json) {
    return Recurso(
      codigo: json['codigo'],
      nombre: json['nombre'],
      unidad: json['unidad'],
      estaActivo: json['estaActivo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'unidad': unidad,
      'estaActivo': estaActivo,
    };
  }
}
