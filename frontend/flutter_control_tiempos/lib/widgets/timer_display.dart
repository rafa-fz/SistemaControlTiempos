import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';

class TimerDisplay extends StatefulWidget {
  final bool isRunning;
  final VoidCallback onToggle;
  final int
  initialSeconds; // Segundos con los que empieza (sincronización con backend)

  const TimerDisplay({
    super.key,
    required this.isRunning,
    required this.onToggle,
    this.initialSeconds = 0,
  });

  @override
  State<TimerDisplay> createState() => _TimerDisplayState();
}

class _TimerDisplayState extends State<TimerDisplay> {
  late Timer _timer;
  late int _secondsElapsed;

  @override
  void initState() {
    super.initState();
    // Inicializamos con el valor que viene del backend
    _secondsElapsed = widget.initialSeconds;

    // Timer que se ejecuta cada segundo para actualizar la UI
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (widget.isRunning) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  @override
  void didUpdateWidget(TimerDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si el widget padre nos manda un nuevo estado (ej: se detuvo desde otra pantalla), actualizamos
    if (oldWidget.isRunning != widget.isRunning) {
      // Aquí podrías sincronizar si fuera necesario
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // Función auxiliar para formatear HH:MM:SS
  String _formatTime(int totalSeconds) {
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Etiqueta superior
          Text(
            "TIEMPO TRANSCURRIDO",
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // El Reloj Digital
          Text(
            _formatTime(_secondsElapsed),
            // CORRECCIÓN: Se usa 'jetBrainsMono' con B mayúscula
            style: GoogleFonts.jetBrainsMono(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // // Botón de Acción (Play/Stop)
          // SizedBox(
          //   width: double.infinity,
          //   height: 56,
          //   child: ElevatedButton.icon(
          //     onPressed: widget.onToggle,
          //     style: ElevatedButton.styleFrom(
          //       // LÓGICA DE COLORES FARBIOPHARMA
          //       // Si corre -> Botón Blanco con texto Rojo (Alerta/Parar)
          //       // Si parado -> Botón Azul con texto Blanco (Acción Principal)
          //       backgroundColor: widget.isRunning
          //           ? Colors.white
          //           : AppColors.farbioBlue,

          //       foregroundColor: widget.isRunning
          //           ? AppColors.farbioRed
          //           : Colors.white,

          //       elevation: 0,
          //       // Borde rojo cuando está corriendo para destacar la acción de "Parar"
          //       side: widget.isRunning
          //           ? const BorderSide(color: AppColors.farbioRed, width: 2)
          //           : null,

          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(12),
          //       ),
          //     ),
          //     icon: Icon(
          //       widget.isRunning
          //           ? Icons.stop_circle_outlined
          //           : Icons.play_circle_outline,
          //       size: 28,
          //     ),
          //     label: Text(
          //       widget.isRunning ? "TERMINAR" : "INICIAR",
          //       style: GoogleFonts.inter(
          //         fontSize: 16,
          //         fontWeight: FontWeight.w600,
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
