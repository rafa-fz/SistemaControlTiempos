class OrdenProduccion {
  final int docentryOrden; 
  final String numeroOrden;
  final String producto;
  final String codigoProducto;
  final double cantidad;
  final String estado;
  final int operariosAsignados;
  // NUEVOS CAMPOS
  final String lote;
  final String almacen;

  OrdenProduccion({
    required this.docentryOrden,
    required this.numeroOrden,
    required this.producto,
    required this.codigoProducto,
    required this.cantidad,
    required this.estado,
    required this.operariosAsignados,
    required this.lote,
    required this.almacen,
  });

  factory OrdenProduccion.fromJson(Map<String, dynamic> json) {
    return OrdenProduccion(
      docentryOrden: json['docentryOrden'] ?? 0,
      numeroOrden: json['numeroOrden'] ?? '',
      producto: json['producto'] ?? '',
      codigoProducto: json['codigoProducto'] ?? '',
      cantidad: (json['cantidad'] ?? 0).toDouble(),
      estado: json['estado'] ?? 'PENDIENTE',
      operariosAsignados: json['operariosAsignados'] ?? 0,
      // RECIBIMOS LOS NUEVOS DATOS
      lote: json['lote'] ?? '---',
      almacen: json['almacen'] ?? '---',
    );
  }
}