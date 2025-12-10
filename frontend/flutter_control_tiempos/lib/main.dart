import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/config/theme.dart';
import 'screens/auth/login_screen_operario.dart'; // Importamos el Operario

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FARBIOPHARMA',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      // INICIO: Pantalla de Operario (Kiosco)
      home: const LoginScreenOperario(), 
    );
  }
}