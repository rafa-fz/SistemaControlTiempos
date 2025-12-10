import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

class AsignacionesService {
  
  Future<List<dynamic>> getOperariosDisponibles() async {
    // Asegúrate que ApiConstants.baseUrl termine en /api/v1
    final url = Uri.parse('${ApiConstants.baseUrl}/Asignaciones/operarios-disponibles');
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
    final url = Uri.parse('${ApiConstants.baseUrl}/Asignaciones/por-orden/$docEntry');
    final response = await http.get(url);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  Future<Map<String, dynamic>?> getMiTarea(String cedula) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Asignaciones/mi-tarea/$cedula');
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

  // Guardar asignación con FECHA
  Future<bool> asignarOperario(String cedulaOp, String cedulaSup, int docEntry, String actividad, String? fechaIso) async {
    // Asegúrate que la URL base en api_constants termine en /api/v1
    final url = Uri.parse('${ApiConstants.baseUrl}/Asignaciones');
    
    final Map<String, dynamic> body = {
      'cedulaOperario': cedulaOp,
      'cedulaSupervisor': cedulaSup,
      'docEntry': docEntry,
      'actividad': actividad,
    };

    // Solo enviamos la fecha si se seleccionó
    if (fechaIso != null) {
      body['fecha'] = fechaIso; 
    }

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      
      if (response.statusCode != 200) {
        print("Error del servidor: ${response.body}"); // Para ver el error en consola
      }
      
      return response.statusCode == 200;
    } catch (e) {
      print("Error de conexión: $e");
      return false;
    }
  }
}