import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../home/home_screen.dart';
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

  // ==========================================
  // LÓGICA DEL TECLADO Y LOGIN
  // ==========================================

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
      } else {
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(builder: (context) => const HomeScreen()),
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

  // ==========================================
  // CONSTRUCCIÓN DE LA UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isLandscape = size.width > size.height; 

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1400), 
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24), // Un poco más de margen a los lados
            child: isLandscape 
                ? _buildLandscapeLayout() 
                : _buildPortraitLayout(),
          ),
        ),
      ),
    );
  }

  // --- DISEÑO VERTICAL (Celular) ---
  Widget _buildPortraitLayout() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildHeader(),
          const SizedBox(height: 30),
          _buildDisplayField(),
          const SizedBox(height: 20),
          _buildKeypadLayout(height: 380),
          const SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );
  }

  // --- DISEÑO HORIZONTAL (Tablet) ---
  Widget _buildLandscapeLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center, // Centrado Vertical General
      children: [
        // COLUMNA IZQUIERDA: Info + Pantalla de números
        Expanded(
          flex: 4, 
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // ¡AQUÍ ESTÁ EL CAMBIO! Centrado vertical en el panel
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(isCompact: true),
              const SizedBox(height: 40), // Espacio fijo en lugar de Spacer
              
              const Text(
                "Ingrese su Cédula:",
                textAlign: TextAlign.center, // Texto centrado
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 15),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0), // Margen para que no toque bordes
                child: _buildDisplayField(),
              ),
              
              const SizedBox(height: 40), // Espacio fijo inferior
              _buildFooter(),
            ],
          ),
        ),
        
        const SizedBox(width: 40), 

        // COLUMNA DERECHA: Teclado Numérico Gigante
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 5))
              ]
            ),
            child: _buildKeypadLayout(height: double.infinity), 
          ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGETS REUTILIZABLES
  // ==========================================

  Widget _buildHeader({bool isCompact = false}) {
    return Column(
      children: [
        Icon(Icons.touch_app_rounded, size: isCompact ? 60 : 80, color: AppColors.primary),
        const SizedBox(height: 15),
        Text(
          "INGRESO DE PERSONAL",
          style: GoogleFonts.inter(fontSize: isCompact ? 24 : 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        if (!isCompact)
        Text(
          "Ingrese su Cédula:",
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildDisplayField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 3),
        boxShadow: [
          BoxShadow(color: AppColors.primaryDark.withOpacity(0.1), blurRadius: 10, offset: const Offset(0,5))
        ],
      ),
      child: TextField(
        controller: _cedulaController,
        readOnly: true, 
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 4, color: AppColors.textPrimary),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: '----------',
          hintStyle: TextStyle(color: AppColors.primary, letterSpacing: 8),
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildKeypadLayout({required double height}) {
    return SizedBox(
      height: height == double.infinity ? null : height, 
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Números
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildNumberRow(['1', '2', '3']),
                _buildNumberRow(['4', '5', '6']),
                _buildNumberRow(['7', '8', '9']),
                _buildNumberRow(['0', 'BORRAR']), 
              ],
            ),
          ),
          
          const SizedBox(width: 20),

          // Botones de Acción (Borrar / Entrar)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: _buildActionButton(
                    icon: Icons.backspace_outlined,
                    color: Colors.red.shade50, // Backspace Claro
                    iconColor: Colors.red,
                    splashColor: Colors.red.withOpacity(0.2),
                    onTap: _onBackspace,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  flex: 2, 
                  child: _buildActionButton(
                    label: "ENTRAR", 
                    color: Colors.blue.shade600,
                    textColor: Colors.white,
                    splashColor: Colors.white.withOpacity(0.3),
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

  Widget _buildNumberRow(List<String> keys) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: keys.map((key) {
          if (key.isEmpty) return const Expanded(child: SizedBox()); 

          // Lógica de color para BORRAR
          final bool isBorrar = key == 'BORRAR';
          final Color bgColor = isBorrar ? Colors.red.shade50 : Colors.grey.shade50; // BORRAR más oscuro que shade50
          final Color txtColor = isBorrar ? Colors.red : Colors.black87;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Material(
                color: bgColor, 
                borderRadius: BorderRadius.circular(12),
                elevation: 1,
                child: InkWell(
                  onTap: () {
                    if (isBorrar) {
                      _onClear();
                    } else {
                      _onKeyPress(key);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  splashColor: isBorrar ? Colors.red.withOpacity(0.3) : AppColors.primary.withOpacity(0.2), 
                  child: Center(
                    child: Text(
                      key,
                      style: GoogleFonts.inter(
                        fontSize: isBorrar ? 20 : 28, // Texto un poco más chico si es BORRAR para que quepa bien
                        fontWeight: FontWeight.w600,
                        color: txtColor,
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
        splashColor: splashColor,
        child: Container(
          alignment: Alignment.center,
          child: isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : (icon != null 
                ? Icon(icon, color: iconColor, size: 32)
                : Text(
                    label ?? "", 
                    style: GoogleFonts.inter(
                      fontSize: 24, 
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
      style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
      textAlign: TextAlign.center,
    );
  }
}