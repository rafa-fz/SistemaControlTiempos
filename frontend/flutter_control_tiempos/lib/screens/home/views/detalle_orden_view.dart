import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/orden_produccion.dart';
import '../../../models/recurso.dart';
import '../../../services/recursos_service.dart';
import '../../../services/asignaciones_service.dart';

class DetalleOrdenView extends StatefulWidget {
  final OrdenProduccion orden;
  final String cedulaSupervisor;
  const DetalleOrdenView({super.key, required this.orden, required this.cedulaSupervisor});

  @override
  State<DetalleOrdenView> createState() => _DetalleOrdenViewState();
}

class _DetalleOrdenViewState extends State<DetalleOrdenView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RecursosService _recursosService = RecursosService();
  final AsignacionesService _asignacionesService = AsignacionesService();
  final TextEditingController _actividadController = TextEditingController();

  late Future<List<Recurso>> _recursosFuture;
  List<dynamic> _operariosDisponibles = [];
  List<dynamic> _equipoAsignado = [];
  String? _selectedOperario;
  DateTime _selectedDate = DateTime.now(); // Fecha por defecto: Hoy

  final Set<String> _selectedOperariosMultiple = {};
  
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
    // Soporta selección múltiple. Si no hay selecciones, intenta con _selectedOperario por compatibilidad.
    final List<String> seleccionadas = _selectedOperariosMultiple.isNotEmpty
        ? _selectedOperariosMultiple.toList()
        : (_selectedOperario != null ? [_selectedOperario!] : []);

    if (seleccionadas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Seleccione al menos un operario")),
      );
      return;
    }
    if (_actividadController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Escriba una actividad")));
      return;
    }

    bool allSuccess = true;
    for (var cedula in seleccionadas) {
      bool exito = await _asignacionesService.asignarOperario(
        cedula,
        widget.cedulaSupervisor,
        widget.orden.docentryOrden,
        _actividadController.text.trim(),
        _selectedDate.toIso8601String(),
      );
      if (!exito) allSuccess = false;
    }

    if (mounted) {
      if (allSuccess) {
        _cargarEquipoAsignado();
        _actividadController.clear();
        setState(() {
          _selectedOperario = null;
          _selectedOperariosMultiple.clear();
        });
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Asignado correctamente"),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error al guardar. Verifique datos."),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

// ...existing code...
void _mostrarModalAsignacion() {
    setState(() => _selectedDate = DateTime.now()); // Resetear fecha al abrir

    final TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          List<dynamic> filteredOperarios() {
            final q = searchController.text.trim().toLowerCase();
            if (q.isEmpty) return _operariosDisponibles;
            return _operariosDisponibles.where((op) {
              final nombre = (op['nombre'] ?? '').toString().toLowerCase();
              final cedula = (op['cedula'] ?? '').toString().toLowerCase();
              return nombre.contains(q) || cedula.contains(q);
            }).toList();
          }

          return AlertDialog(
            title: Text(
              "Asignar Tarea",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: AppColors.farbioBlue,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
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
                  const SizedBox(height: 12),

                  // 2. BUSCADOR + LISTA MULTISELECCIÓN
                  Text("Operarios", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: "Buscar por nombre o cédula",
                    ),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: Builder(builder: (context) {
                      final list = filteredOperarios();
                      if (list.isEmpty) return const Center(child: Text("No se encontraron operarios"));
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: list.length,
                        itemBuilder: (ctx, i) {
                          final op = list[i];
                          final ced = op['cedula'].toString();
                          final nombre = op['nombre'].toString();
                          final isSelected = _selectedOperariosMultiple.contains(ced);
                          return CheckboxListTile(
                            value: isSelected,
                            title: Text(nombre),
                            subtitle: Text(ced),
                            onChanged: (v) => setModalState(() {
                              if (v == true) {
                                _selectedOperariosMultiple.add(ced);
                              } else {
                                _selectedOperariosMultiple.remove(ced);
                              }
                            }),
                          );
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),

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
    ).then((_) {
      // Desechar controller al cerrar el diálogo
      searchController.dispose();
    });
  }
// ...existing code...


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
              backgroundColor: AppColors.farbioBlue.withOpacity(0.2),
              child: const Icon(Icons.person, color: AppColors.primary),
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

  // // Función auxiliar para colores de estado
  // Color _getColorEstado(String? estado) {
  //   switch (estado) {
  //     case "EN PROCESO":
  //       return AppColors.success;
  //     case "PAUSADA":
  //       return AppColors.warning;
  //     case "COMPLETADA":
  //       return Colors.grey;
  //     default:
  //       return AppColors.farbioBlue; // Pendiente
  //   }
  // }

  // Widget _buildTabEquipo() {
  //   // Listener para redibujar si cambia algo
  //   _tabController.addListener(() {
  //     if (_tabController.indexIsChanging) setState(() {});
  //   });

  //   if (_equipoAsignado.isEmpty) {
  //     return Center(
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Icon(
  //             Icons.group_off_outlined,
  //             size: 64,
  //             color: AppColors.textLight.withOpacity(0.5),
  //           ),
  //           const SizedBox(height: 16),
  //           Text(
  //             "No hay personal asignado",
  //             style: GoogleFonts.inter(
  //               fontSize: 16,
  //               color: AppColors.textSecondary,
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   return ListView.builder(
  //     padding: const EdgeInsets.all(16),
  //     itemCount: _equipoAsignado.length,
  //     itemBuilder: (ctx, i) {
  //       final op = _equipoAsignado[i];

  //       // Parsear fecha
  //       String fechaStr = "";
  //       if (op['horaInicio'] != null) {
  //         DateTime f = DateTime.parse(op['horaInicio']);
  //         fechaStr = DateFormat('dd/MM').format(f);
  //       }

  //       // Estado (Asumimos que el backend manda 'estadoAsignacion', si no, por defecto 'PENDIENTE')
  //       String estado = op['estadoAsignacion'] ?? "PENDIENTE";

  //       return Card(
  //         elevation: 0,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12),
  //           side: const BorderSide(color: AppColors.cardBorder),
  //         ),
  //         margin: const EdgeInsets.only(bottom: 12),
  //         child: ListTile(
  //           contentPadding: const EdgeInsets.symmetric(
  //             horizontal: 16,
  //             vertical: 8,
  //           ),
  //           leading: CircleAvatar(
  //             backgroundColor: AppColors.farbioBlue.withOpacity(0.1),
  //             child: Text(
  //               op['nombre'].toString().substring(0, 1),
  //               style: const TextStyle(
  //                 color: AppColors.farbioBlue,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           title: Text(
  //             op['nombre'],
  //             style: GoogleFonts.inter(fontWeight: FontWeight.bold),
  //           ),

  //           subtitle: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(height: 4),
  //               Text(
  //                 "Tarea: ${op['actividad'] ?? 'General'}",
  //                 style: const TextStyle(fontWeight: FontWeight.w500),
  //               ),
  //               Text(
  //                 "Fecha: $fechaStr",
  //                 style: TextStyle(fontSize: 12, color: AppColors.textLight),
  //               ),
  //             ],
  //           ),

  //           // AQUÍ ESTÁ EL CAMBIO: Chip de Estado Dinámico
  //           trailing: Chip(
  //             label: Text(
  //               estado,
  //               style: const TextStyle(
  //                 color: Colors.white,
  //                 fontSize: 10,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             backgroundColor: _getColorEstado(estado),
  //             padding: EdgeInsets.zero,
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

}
