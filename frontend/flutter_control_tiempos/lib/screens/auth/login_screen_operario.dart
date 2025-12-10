import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../operario/Operario_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _cedulaController = TextEditingController();
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _cedulaController.dispose();
    super.dispose();
  }

  // --- LÓGICA DEL TECLADO ---

  void _onKeyPress(String value) {
    if (_cedulaController.text.length < 10) {
      setState(() {
        _cedulaController.text = _cedulaController.text + value;
      });
    }
  }

  void _onBackspace() {
    if (_cedulaController.text.isNotEmpty) {
      setState(() {
        _cedulaController.text = _cedulaController.text.substring(0, _cedulaController.text.length - 1);
      });
    }
  }

  void _onClear() {
    setState(() {
      _cedulaController.clear();
    });
  }

  Future<void> _handleLogin() async {
    if (_cedulaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingrese la cédula'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.login(
        _cedulaController.text.trim(),
        "", 
      );

      if (!mounted) return;
      
      if (response.rol == "operario") { 
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(builder: (context) => OperarioScreen(
             nombreOperario: response.nombre,
             cedulaOperario: response.cedula,
             cargoOperario: response.cargo,
           )),
         );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWebOrTablet = size.width > 600;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWebOrTablet ? 500 : 350,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildDisplayField(),
                  const SizedBox(height: 20),
                  _buildKeypadLayout(),
                  const SizedBox(height: 20),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Icon(Icons.touch_app_rounded, size: 60, color: AppColors.primary),
        const SizedBox(height: 10),
        Text(
          "INGRESO DE PERSONAL",
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        Text(
          "Digite su número de cédula",
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildDisplayField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,4))
        ],
      ),
      child: TextField(
        controller: _cedulaController,
        readOnly: true, 
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: '----------',
          hintStyle: TextStyle(color: Colors.black12, letterSpacing: 2),
        ),
      ),
    );
  }

  // --- TECLADO MEJORADO CON EFECTO DE PRESIÓN ---
  Widget _buildKeypadLayout() {
    return SizedBox(
      height: 380, // Un poco más alto para comodidad
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // LADO IZQUIERDO: Números
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildNumberRow(['1', '2', '3']),
                _buildNumberRow(['4', '5', '6']),
                _buildNumberRow(['7', '8', '9']),
                // CAMBIO AQUÍ: Reemplacé '.' por '' (vacío)
                _buildNumberRow(['', '0', 'CLR']), 
              ],
            ),
          ),
          
          const SizedBox(width: 12),

          // LADO DERECHO: Acciones
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: _buildActionButton(
                    icon: Icons.backspace_outlined,
                    color: Colors.red.shade50,
                    iconColor: Colors.red,
                    splashColor: Colors.red.withOpacity(0.2), // Color del efecto al presionar
                    onTap: _onBackspace,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  flex: 2, 
                  child: _buildActionButton(
                    label: "ENTRAR",
                    color: Colors.blue.shade600,
                    textColor: Colors.white,
                    splashColor: Colors.white.withOpacity(0.3), // Color del efecto
                    isLoading: _isLoading,
                    onTap: _handleLogin, 
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Fila de números corregida
  Widget _buildNumberRow(List<String> keys) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: keys.map((key) {
          
          // Si la tecla es vacía, devolvemos un espacio transparente y no cliqueable
          if (key.isEmpty) {
            return const Expanded(child: SizedBox());
          }

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6.0), // Espacio entre botones
              // USAMOS MATERIAL PARA QUE EL INKWELL SE VEA BIEN
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                elevation: 2, // Sombra suave
                shadowColor: Colors.black12,
                child: InkWell(
                  onTap: () {
                    if (key == 'CLR') {
                      _onClear();
                    } else {
                      _onKeyPress(key);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  // Colores del efecto al presionar (Sombreado)
                  splashColor: Colors.blue.withOpacity(0.2), 
                  highlightColor: Colors.blue.withOpacity(0.1),
                  
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      key,
                      style: GoogleFonts.inter(
                        fontSize: 26, 
                        fontWeight: FontWeight.w600,
                        color: key == 'CLR' ? Colors.red : Colors.black87
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Botón de acción con efecto corregido
  Widget _buildActionButton({
    IconData? icon, 
    String? label, 
    required Color color, 
    Color? iconColor, 
    Color? textColor,
    Color? splashColor,
    bool isLoading = false,
    required VoidCallback onTap
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: splashColor ?? Colors.black12,
        child: Container(
          alignment: Alignment.center,
          child: isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : (icon != null 
                ? Icon(icon, color: iconColor, size: 30)
                : Text(
                    label ?? "", 
                    style: GoogleFonts.inter(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold, 
                      color: textColor
                    )
                  )
              ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Text(
      '© 2025 FARBIOPHARMA S.A.',
      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
    );
  }
}