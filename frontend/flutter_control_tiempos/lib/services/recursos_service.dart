import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/recurso.dart';

class RecursosService {
  
  // Obtener lista de máquinas por orden
  Future<List<Recurso>> getRecursos(int docEntry) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Recursos/por-orden/$docEntry');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((item) => Recurso.fromJson(item)).toList();
      } else {
        throw Exception('Error cargando recursos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Dar Play/Stop a la máquina
  Future<Map<String, dynamic>> registrarTiempo(String codigoRecurso) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Recursos/registrar-tiempo');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'codigo': codigoRecurso, 
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // { estado: "INICIADO", ... }
      } else {
        throw Exception('Error al registrar tiempo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}