import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/orden_produccion.dart';
import '../../models/recurso.dart';
import '../../services/recursos_service.dart';
import '../../services/asignaciones_service.dart';

class DetalleOrdenScreen extends StatefulWidget {
  final OrdenProduccion orden;
  const DetalleOrdenScreen({super.key, required this.orden});

  @override
  State<DetalleOrdenScreen> createState() => _DetalleOrdenScreenState();
}

class _DetalleOrdenScreenState extends State<DetalleOrdenScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RecursosService _recursosService = RecursosService();
  final AsignacionesService _asignacionesService = AsignacionesService();
  final TextEditingController _actividadController = TextEditingController();

  late Future<List<Recurso>> _recursosFuture;
  List<dynamic> _operariosDisponibles = [];
  List<dynamic> _equipoAsignado = [];
  String? _selectedOperario;
  DateTime _selectedDate = DateTime.now(); // Fecha por defecto: Hoy

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cargarDatos();
    _cargarListasOperarios();
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _actividadController.dispose();
    super.dispose();
  }

  void _cargarDatos() {
    setState(() {
      // Usamos el DocEntry real de la orden seleccionada
      _recursosFuture = _recursosService.getRecursos(
        widget.orden.docentryOrden,
      );
    });
    _cargarEquipoAsignado();
  }

  Future<void> _cargarListasOperarios() async {
    try {
      var ops = await _asignacionesService.getOperariosDisponibles();
      setState(() => _operariosDisponibles = ops);
    } catch (e) {
      print("Error cargando operarios: $e");
    }
  }

  Future<void> _cargarEquipoAsignado() async {
    try {
      var equipo = await _asignacionesService.getAsignados(
        widget.orden.docentryOrden,
      );
      setState(() => _equipoAsignado = equipo);
    } catch (e) {
      print("Error cargando equipo: $e");
    }
  }

  Future<void> _asignarOperario() async {
    if (_selectedOperario == null) return;
    if (_actividadController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Escriba una actividad")));
      return;
    }

    // ¡OJO! Aquí debes poner una cédula de supervisor QUE EXISTA en tu base de datos.
    // Si usas "1717171717" y ese usuario no existe, fallará por llave foránea.
    const String cedulaSupervisorReal = "1727683656";

    bool exito = await _asignacionesService.asignarOperario(
      _selectedOperario!,
      cedulaSupervisorReal,
      widget.orden.docentryOrden,
      _actividadController.text.trim(),
      _selectedDate.toIso8601String(), // Enviamos la fecha seleccionada
    );

    if (exito && mounted) {
      _cargarEquipoAsignado();
      _actividadController.clear();
      setState(() => _selectedOperario = null);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Asignado correctamente"),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al guardar. Verifique datos."),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _mostrarModalAsignacion() {
    setState(() => _selectedDate = DateTime.now()); // Resetear fecha al abrir

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            title: Text(
              "Asignar Tarea",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: AppColors.farbioBlue,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. SELECTOR DE FECHA
                Text(
                  "Fecha de Ejecución:",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime(2026),
                    );
                    if (d != null) setModalState(() => _selectedDate = d);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.cardBorder),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd / MMM / yyyy').format(_selectedDate),
                        ),
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: AppColors.farbioBlue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. SELECTOR DE OPERARIO
                DropdownButtonFormField<String>(
                  value: _selectedOperario,
                  hint: const Text("Seleccione operario"),
                  isExpanded: true,
                  items: _operariosDisponibles.map<DropdownMenuItem<String>>((
                    op,
                  ) {
                    return DropdownMenuItem(
                      value: op['cedula'],
                      child: Text(op['nombre']),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setModalState(() => _selectedOperario = val),
                ),
                const SizedBox(height: 16),

                // 3. ACTIVIDAD
                TextField(
                  controller: _actividadController,
                  decoration: const InputDecoration(
                    labelText: "Actividad",
                    hintText: "Ej: Pesaje, Limpieza",
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: _asignarOperario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.farbioBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Guardar"),
              ),
            ],
          );
        },
      ),
    );
  }

  // Lógica de Máquina (Play/Stop)
  Future<void> _toggleTiempo(String codigoRecurso) async {
    // OJO: String codigo
    try {
      await _recursosService.registrarTiempo(codigoRecurso); // Pasamos String
      _cargarDatos();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          "Orden ${widget.orden.numeroOrden}",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
            ),
            label: const Text(
              "Cierre Diario",
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // CABECERA MEJORADA (Lote y Almacén)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${widget.orden.codigoProducto} - ${widget.orden.producto}",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.farbioBlue,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _info("Lote", widget.orden.lote), // Muestra Lote
                    _info("Almacén", widget.orden.almacen), // Muestra Almacén
                    _info("Cant.", "${widget.orden.cantidad}"),
                    _info("Estado", widget.orden.estado),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 1),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.farbioBlue,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.farbioBlue,
              tabs: const [
                Tab(text: "RECURSOS"),
                Tab(text: "PERSONAL & ACTIVIDADES"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildRecurso(), _buildOperario()],
            ),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: _mostrarModalAsignacion,
              label: const Text(
                "Asignar Tarea",
                style: TextStyle(color: Colors.white),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              backgroundColor: AppColors.farbioBlue,
            )
          : null,
    );
  }

  Widget _info(String t, String v) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(t, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      Text(
        v,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  Widget _buildRecurso() {
    return FutureBuilder<List<Recurso>>(
      future: _recursosFuture,
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (!snap.hasData || snap.data!.isEmpty)
          return const Center(child: Text("No hay recursos asignados."));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.length,
          itemBuilder: (ctx, i) {
            final r = snap.data![i];
            return Card(
              child: ListTile(
                leading: Icon(
                  Icons.settings,
                  color: r.estaActivo ? AppColors.success : Colors.grey,
                ),
                title: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "${r.codigo}: ",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: r.nombre),
                    ],
                  ),
                ),
                subtitle: Text(r.unidad),
                trailing: ElevatedButton(
                  onPressed: () => _toggleTiempo(
                    r.codigo.toString(),
                  ), // Convertir a String si el modelo es int
                  style: ElevatedButton.styleFrom(
                    backgroundColor: r.estaActivo
                        ? Colors.white
                        : AppColors.farbioBlue,
                  ),
                  child: Text("ASIGNAR", style: TextStyle(color: Colors.white)),
                  // child: Text(r.estaActivo ? "PARAR" : "ASIGNAR", style: TextStyle(color: r.estaActivo ? AppColors.error : Colors.white)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOperario() {
    if (_equipoAsignado.isEmpty)
      return const Center(child: Text("No hay tareas planificadas."));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _equipoAsignado.length,
      itemBuilder: (ctx, i) {
        final op = _equipoAsignado[i];
        // Parsear fecha
        String fecha = "";
        if (op['horaInicio'] != null) {
          DateTime f = DateTime.parse(op['horaInicio']);
          fecha = DateFormat('dd/MM').format(f);
        }
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.farbioBlue.withOpacity(0.1),
              child: Text(op['nombre'][0]),
            ),
            title: Text(
              op['nombre'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${op['actividad']} - $fecha"),
            trailing: const Icon(Icons.check, color: AppColors.success),
          ),
        );
      },
    );
  }

  // Función auxiliar para colores de estado
  Color _getColorEstado(String? estado) {
    switch (estado) {
      case "EN PROCESO":
        return AppColors.success;
      case "PAUSADA":
        return AppColors.warning;
      case "COMPLETADA":
        return Colors.grey;
      default:
        return AppColors.farbioBlue; // Pendiente
    }
  }

  Widget _buildTabEquipo() {
    // Listener para redibujar si cambia algo
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) setState(() {});
    });

    if (_equipoAsignado.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.group_off_outlined,
              size: 64,
              color: AppColors.textLight.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              "No hay personal asignado",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _equipoAsignado.length,
      itemBuilder: (ctx, i) {
        final op = _equipoAsignado[i];

        // Parsear fecha
        String fechaStr = "";
        if (op['horaInicio'] != null) {
          DateTime f = DateTime.parse(op['horaInicio']);
          fechaStr = DateFormat('dd/MM').format(f);
        }

        // Estado (Asumimos que el backend manda 'estadoAsignacion', si no, por defecto 'PENDIENTE')
        String estado = op['estadoAsignacion'] ?? "PENDIENTE";

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: AppColors.farbioBlue.withOpacity(0.1),
              child: Text(
                op['nombre'].toString().substring(0, 1),
                style: const TextStyle(
                  color: AppColors.farbioBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              op['nombre'],
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),

            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  "Tarea: ${op['actividad'] ?? 'General'}",
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  "Fecha: $fechaStr",
                  style: TextStyle(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),

            // AQUÍ ESTÁ EL CAMBIO: Chip de Estado Dinámico
            trailing: Chip(
              label: Text(
                estado,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: _getColorEstado(estado),
              padding: EdgeInsets.zero,
            ),
          ),
        );
      },
    );
  }
}
