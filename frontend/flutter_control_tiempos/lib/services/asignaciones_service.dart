import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/evento_calendario.dart';

class AsignacionesService {
  Future<List<dynamic>> getOperariosDisponibles() async {
    // Asegúrate que ApiConstants.baseUrl termine en /api/v1
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Asignaciones/operarios-disponibles',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) return jsonDecode(response.body);
      print("Error API Ops: ${response.body}"); // Debug
      return [];
    } catch (e) {
      print("Excepción Ops: $e");
      return [];
    }
  }

  Future<List<dynamic>> getAsignados(int docEntry) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Asignaciones/orden/$docEntry',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  Future<Map<String, dynamic>?> obtenerMiAsignacion(String cedula) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Asignaciones/mi-asignacion/$cedula',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print("Error obteniendo tarea: $e");
    }
    return null; // Si no hay tarea o falla
  }

  Future<List<EventoCalendario>> getEventosPorMes(
    int mes,
    int anio,
    String areaSup,
  ) async {
    // Codificamos el área para que pase bien por la URL (espacios, tildes, etc.)
    final areaSupEncoded = Uri.encodeComponent(areaSup);
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Asignaciones/calendario?mes=$mes&anio=$anio&areaSup=$areaSupEncoded',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => EventoCalendario.fromJson(json)).toList();
      } else {
        print("Error fetching events: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Error conexión calendario: $e");
      return [];
    }
  }

  // Guardar asignación con FECHA y HORA combinadas
  Future<bool> asignarOperario(
    String cedulaOp,
    String cedulaSup,
    int docEntry,
    String actividad,
    String? fechaIso,
  ) async {
    // Asegúrate que la URL base en api_constants termine en /api/v1
    final url = Uri.parse('${ApiConstants.baseUrl}/Asignaciones');

    final Map<String, dynamic> body = {
      'cedulaOperario': cedulaOp,
      'cedulaSupervisor': cedulaSup,
      'docentryOrden':
          docEntry, // Corregido: coincide con propiedad C# 'DocentryOrden'
      'actividad': actividad,
      'estadoAsignacion':
          'ACTIVO', // Agregado: Requerido por el DTO C# (non-nullable)
    };

    // Solo enviamos la fecha si se seleccionó
    if (fechaIso != null) {
      body['fechaInicio'] =
          fechaIso; // Corregido: coincide con propiedad C# 'FechaInicio'
    }

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        print(
          "Error del servidor (${response.statusCode}): ${response.body}",
        ); // Para ver el error en consola
      }

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error de conexión: $e");
      return false;
    }
  }
}
