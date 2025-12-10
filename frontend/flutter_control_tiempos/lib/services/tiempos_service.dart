import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

class TiemposService {
  
  // Ahora recibe int (ID) en lugar de String (Cédula)
  Future<Map<String, dynamic>> toggleTiempo(int idAsignacion) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/operario/toggle');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idAsignacion': idAsignacion}), // Enviamos ID
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      throw Exception("Error de conexión: $e");
    }
  }

  Future<Map<String, dynamic>> getEstado(int idAsignacion) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Tiempos/operario/estado/$idAsignacion');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      print("Error estado: $e");
    }
    return {'corriendo': false, 'segundosTranscurridos': 0};
  }
}