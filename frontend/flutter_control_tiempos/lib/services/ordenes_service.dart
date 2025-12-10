import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/orden_produccion.dart';

class OrdenesService {
  Future<List<OrdenProduccion>> getOrdenes() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Ordenes'); 

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((item) => OrdenProduccion.fromJson(item)).toList();
      } else {
        throw Exception('Error al cargar órdenes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}