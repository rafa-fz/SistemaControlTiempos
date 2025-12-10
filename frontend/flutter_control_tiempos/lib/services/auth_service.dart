import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/login_response.dart';
import '../models/models.dart'; // Para el DTO si lo tienes o enviar mapa directo

class AuthService {
  Future<LoginResponse> login(String cedula, String password) async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}');
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'cedula': cedula,
          'contrasena': password, // Debe coincidir con tu LoginDTO de .NET
        }),
      );

      if (response.statusCode == 200) {
        // Éxito: Convertimos el JSON a nuestro modelo Dart
        return LoginResponse.fromJson(jsonDecode(response.body));
      } else {
        // Error controlado (ej. credenciales mal, usuario bloqueado)
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['mensaje'] ?? 'Error de autenticación');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}