import 'package:flutter/material.dart';

class EventoCalendario {
  final int id;
  final String titulo;       // Ej: "OP #500 - Troquelado"
  final String descripcion;  // Ej: "Caja 20x20 (Juan Perez)"
  final DateTime fecha;
  final Color color;
  final String tipo;

  EventoCalendario({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.fecha,
    required this.color,
    required this.tipo,
  });

  factory EventoCalendario.fromJson(Map<String, dynamic> json) {
    return EventoCalendario(
      id: json['id'] ?? 0,
      titulo: json['titulo'] ?? 'Sin título',
      descripcion: json['descripcion'] ?? '',
      fecha: DateTime.parse(json['fecha']),
      tipo: json['tipo'] ?? 'General',
      // Asignamos color según el tipo de actividad para dar feedback visual
      color: _getColorPorActividad(json['tipo']),
    );
  }

  static Color _getColorPorActividad(String? tipo) {
    switch (tipo?.toLowerCase()) {
      case 'troquelado': return Colors.orange;
      case 'impresion': return Colors.blue;
      case 'pegado': return Colors.green;
      case 'guillotina': return Colors.redAccent;
      default: return Colors.indigo;
    }
  }
}