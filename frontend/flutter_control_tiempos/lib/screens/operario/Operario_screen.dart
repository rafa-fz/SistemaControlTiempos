import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/timer_display.dart';
import '../../services/asignaciones_service.dart';
import '../../services/tiempos_service.dart';

// Enum para controlar la UI fácilmente
enum EstadoReloj { sinIniciar, corriendo, pausado }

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

  // Estado local
  EstadoReloj _estado = EstadoReloj.sinIniciar;
  int _initialSeconds = 0;

  // IDs necesarios para el backend
  int _idTiempoActual = 0;
  int _idParadaActual = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatosCompletos();
  }

  Future<void> _cargarDatosCompletos() async {
    setState(() => _cargando = true);
    // 1. Cargar Tarea asignada
    var tarea = await _asignacionesService.obtenerMiAsignacion(
      widget.cedulaOperario,
    );

    if (tarea != null) {
      int idAsignacion = tarea['idAsignacion'];
      // 2. Consultar estado al backend
      var estadoApi = await _tiemposService.getEstado(idAsignacion);

      if (mounted) {
        setState(() {
          _tareaActual = tarea;
          _initialSeconds = estadoApi['segundosTranscurridos'] ?? 0;
          _idTiempoActual =
              estadoApi['idTiempo'] ?? 0; // Backend debe devolver esto
          _idParadaActual =
              estadoApi['idParada'] ?? 0; // Backend debe devolver esto

          // Determinar estado UI
          if (estadoApi['pausado'] == true) {
            _estado = EstadoReloj.pausado;
          } else if (estadoApi['corriendo'] == true) {
            _estado = EstadoReloj.corriendo;
          } else {
            _estado = EstadoReloj.sinIniciar;
          }
          _cargando = false;
        });
      }
    } else {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // --- ACCIONES ---

  Future<void> _iniciarTurno() async {
    if (_tareaActual == null) return;
    bool exito = await _tiemposService.iniciarTiempo(
      _tareaActual!['idAsignacion'],
    );
    if (exito) _cargarDatosCompletos(); // Recargar para obtener ID y estado
  }

  Future<void> _pausarTiempo() async {
    // Pedir motivo con Popup
    String? motivo = await _mostrarDialogoMotivo();
    if (motivo != null && motivo.isNotEmpty) {
      // Llamar servicio de Pausa
      bool exito = await _tiemposService.iniciarParada(_idTiempoActual, motivo);
      if (exito) _cargarDatosCompletos();
    }
  }

  Future<void> _reanudarTiempo() async {
    // Llamar servicio de Fin Parada
    bool exito = await _tiemposService.finParada(_idParadaActual);
    if (exito) _cargarDatosCompletos();
  }

  Future<void> _terminarTurno() async {
    // Confirmación
    bool confirmar = await _mostrarDialogoConfirmacion();
    if (confirmar) {
      bool exito = await _tiemposService.detenerTiempo(
        _tareaActual!['idAsignacion'],
      );
      if (exito) _cargarDatosCompletos();
    }
  }

  // --- POPUPS ---

  Future<String?> _mostrarDialogoMotivo() async {
    TextEditingController motivoController = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Motivo de la Pausa"),
        content: TextField(
          controller: motivoController,
          decoration: const InputDecoration(
            hintText: "Ej: Almuerzo, Daño máquina...",
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, motivoController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.farbioBlue,
            ),
            child: const Text(
              "Guardar Pausa",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _mostrarDialogoConfirmacion() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("¿Terminar Turno?"),
            content: const Text(
              "Esta acción detendrá el cronómetro y cerrará la asignación actual.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.farbioRed,
                ),
                child: const Text(
                  "TERMINAR",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;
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
              height: kToolbarHeight * 0.9,
              fit: BoxFit.contain,
              errorBuilder: (c, e, s) => const Icon(
                Icons.factory,
                color: AppColors.farbioBlue,
                size: kToolbarHeight * 0.9,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "HOLA, ${widget.nombreOperario}",
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: AppColors.farbioBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textSecondary),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  if (_tareaActual != null) ...[
                    // --- TARJETA DE INFORMACIÓN ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.farbioBlue,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.farbioBlue.withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            "TU TAREA ASIGNADA",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              letterSpacing: 1.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _tareaActual!['actividad'] ?? "Operación General",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.farbioBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: Text(
                              "Orden: ${_tareaActual!['docnumOrden'] ?? _tareaActual!['numeroOrden']}",
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            backgroundColor: AppColors.surface,
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // ESTADO SIN TAREA
                    const Expanded(
                      child: Center(child: Text("No tienes tareas asignadas.")),
                    ),
                  ],

                  const Spacer(),

                  // --- RELOJ ---
                  if (_tareaActual != null)
                    // Nota: TimerDisplay necesita soportar 'Pausado' visualmente si deseas
                    // Por ahora usamos la versión estándar.
                    TimerDisplay(
                      // El reloj corre solo si el estado es 'corriendo'
                      isRunning: _estado == EstadoReloj.corriendo,
                      initialSeconds: _initialSeconds,
                      // Eliminamos el onToggle directo del widget hijo, controlamos botones afuera
                      onToggle: () {},
                    ),

                  const SizedBox(height: 30),

                  // --- BOTONES DE ACCIÓN ---
                  if (_tareaActual != null) _buildActionButtons(),

                  const Spacer(),
                ],
              ),
            ),
    );
  }

  Widget _buildActionButtons() {
    switch (_estado) {
      case EstadoReloj.sinIniciar:
        return SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            onPressed: _iniciarTurno,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.farbioBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.play_circle_fill,
              color: Colors.white,
              size: 30,
            ),
            label: Text(
              "INICIAR TURNO",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        );

      case EstadoReloj.corriendo:
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _pausarTiempo, // Acción PAUSAR
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange, // Naranja
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.pause_circle_filled,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "PAUSAR",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _terminarTurno, // Acción TERMINAR
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.farbioRed, // Rojo
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.stop_circle, color: Colors.white),
                  label: const Text(
                    "TERMINAR",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

      case EstadoReloj.pausado:
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _reanudarTiempo, // Acción REANUDAR
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success, // Verde
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.play_circle_fill, color: Colors.white),
                  label: const Text(
                    "REANUDAR",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            // Opcional: ¿Se puede terminar estando pausado?
            // Si quieres permitirlo, descomenta esto:
            /*
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _terminarTurno,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.farbioRed),
                  icon: const Icon(Icons.stop_circle, color: Colors.white),
                  label: const Text("TERMINAR", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
            */
          ],
        );
    }
  }
}
