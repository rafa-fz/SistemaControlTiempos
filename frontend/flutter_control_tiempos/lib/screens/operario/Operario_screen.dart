import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/timer_display.dart';
import '../../services/asignaciones_service.dart';
import '../../services/tiempos_service.dart'; 

class OperarioScreen extends StatefulWidget {
  final String nombreOperario;
  final String cedulaOperario;
  final String cargoOperario;
  
  const OperarioScreen({
    super.key, 
    required this.nombreOperario, 
    required this.cedulaOperario,
    required this.cargoOperario,
  });

  @override
  State<OperarioScreen> createState() => _OperarioScreenState();
}

class _OperarioScreenState extends State<OperarioScreen> {
  final AsignacionesService _asignacionesService = AsignacionesService();
  final TiemposService _tiemposService = TiemposService();
  
  Map<String, dynamic>? _tareaActual;
  bool _cargando = true;
  bool _isRunning = false;
  int _initialSeconds = 0; // Variable para guardar el tiempo recuperado

  @override
  void initState() {
    super.initState();
    _cargarDatosCompletos();
  }

  Future<void> _cargarDatosCompletos() async {
    // 1. Cargar Tarea
    var tarea = await _asignacionesService.getMiTarea(widget.cedulaOperario);
    
    if (tarea != null) {
        // 2. Obtener el ID de la asignación que vino del backend
        int idAsignacion = tarea['idAsignacion']; 
        
        // 3. Consultar estado usando ese ID exacto
        var estadoReloj = await _tiemposService.getEstado(idAsignacion);
        
        if (mounted) {
          setState(() {
            _tareaActual = tarea;
            _isRunning = estadoReloj['corriendo'] ?? false;
            _initialSeconds = estadoReloj['segundosTranscurridos'] ?? 0;
            _cargando = false;
          });
        }
    } else {
        if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _handleToggleTimer() async {
    if (_tareaActual == null) return;
    
    try {
      // CAMBIO: Enviamos el ID de la asignación actual
      int idAsignacion = _tareaActual!['idAsignacion'];
      
      final resultado = await _tiemposService.toggleTiempo(idAsignacion);
      
      setState(() {
        _isRunning = resultado['estado'] == 'INICIADO';
        if (_isRunning) _initialSeconds = 0;
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al registrar tiempo."), backgroundColor: AppColors.error)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_farbio.png', 
              // height: 100,
              height: kToolbarHeight * 0.9,
              fit: BoxFit.contain,
              errorBuilder: (c,e,s) => const Icon(Icons.factory, color: AppColors.farbioBlue, size: kToolbarHeight * 0.9),
            ),
            const SizedBox(width: 12),
            Text("     HOLA, ${widget.nombreOperario} | ${widget.cargoOperario}", style: GoogleFonts.inter(color: AppColors.farbioBlue, fontWeight: FontWeight.bold, fontSize: 20)),
            // Text("Hola, ${widget.nombreOperario}", style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textSecondary, size: kToolbarHeight * 0.7), 
            onPressed: () => Navigator.pushReplacementNamed(context, '/')
          ),
        ],
      ),
      body: _cargando 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_tareaActual != null) ...[
                  // TARJETA DE TAREA
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.farbioBlue, width: 2),
                      boxShadow: [BoxShadow(color: AppColors.farbioBlue.withOpacity(0.1), blurRadius: 12, offset: const Offset(0,4))]
                    ),
                    child: Column(
                      children: [
                        Text("TU TAREA ASIGNADA", style: GoogleFonts.inter(fontSize: 12, letterSpacing: 1.5, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text(
                          _tareaActual!['actividad'] ?? "Operación General", 
                          textAlign: TextAlign.center, 
                          style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.farbioBlue)
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          label: Text("Orden: ${_tareaActual!['numeroOrden']}", style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                          backgroundColor: AppColors.surface,
                        ),
                        const SizedBox(height: 8),
                        Text(_tareaActual!['producto'] ?? '', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ] else ...[
                  // SI NO HAY TAREA
                  Container(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.task_alt, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text("No tienes tareas asignadas.", style: GoogleFonts.inter(fontSize: 18, color: AppColors.textSecondary)),
                          TextButton(onPressed: _cargarDatosCompletos, child: const Text("Actualizar"))
                        ],
                      ),
                    ),
                  )
                ],
                
                const Spacer(),
                
                // RELOJ GIGANTE
                if (_tareaActual != null)
                  TimerDisplay(
                    isRunning: _isRunning,
                    // ESTO ES LO QUE FALTABA: Pasar el tiempo recuperado al reloj
                    initialSeconds: _initialSeconds, 
                    onToggle: _handleToggleTimer,
                  ),
                
                const Spacer(),
              ],
            ),
          ),
    );
  }
}