import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

class TiemposService {
  // 1. Iniciar Tiempo (POST /iniciar)
  Future<bool> iniciarTiempo(int idAsignacion) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/iniciar');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idAsignacion': idAsignacion}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error iniciar: $e");
      return false;
    }
  }

  // 2. Detener Tiempo (POST /detener)
  Future<bool> detenerTiempo(int idAsignacion) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/detener');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idAsignacion': idAsignacion}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error detener: $e");
      return false;
    }
  }

  // 3. Iniciar Parada (POST /parada/iniciar)
  // Necesitamos el ID del proceso (TiempoOperario) actual, no solo la asignación
  Future<bool> iniciarParada(int idTiempoOperario, String motivo) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/parada/iniciar');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idProceso': idTiempoOperario, // El backend espera 'IdProceso'
          'motivo': motivo,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error iniciar parada: $e");
      return false;
    }
  }

  // 4. Finalizar Parada (POST /parada/fin)
  Future<bool> finParada(int idParada) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/parada/fin');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idParada': idParada}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error fin parada: $e");
      return false;
    }
  }

  // 5. Obtener Estado (GET)
  // Asegúrate de que tu backend devuelva también 'idTiempo' y 'idParadaActual' si existen
  Future<Map<String, dynamic>> getEstado(int idAsignacion) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Tiempos/operario/estado/$idAsignacion',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      print("Error estado: $e");
    }
    // Retorno por defecto si falla
    return {
      'corriendo': false,
      'pausado': false,
      'segundosTranscurridos': 0,
      'idTiempo': 0, // Necesario para pausar
      'idParada': 0, // Necesario para reanudar
    };
  }
}
