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
  final String areaSupervisor;

  const DetalleOrdenView({
    super.key,
    required this.orden,
    required this.cedulaSupervisor,
    required this.areaSupervisor,
  });

  @override
  State<DetalleOrdenView> createState() => _DetalleOrdenViewState();
}

class _DetalleOrdenViewState extends State<DetalleOrdenView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RecursosService _recursosService = RecursosService();
  final AsignacionesService _asignacionesService = AsignacionesService();
  final TextEditingController _actividadController = TextEditingController();

  List<Recurso> _recursosOrden = [];
  bool _isLoadingRecursos = true;
  List<dynamic> _operariosDisponibles = [];
  List<dynamic> _equipoAsignado = [];

  String? _selectedOperario;
  DateTime _selectedDate = DateTime.now();
  // NUEVO: Variable para la hora
  TimeOfDay _selectedTime = TimeOfDay.now();
  final Set<String> _selectedOperariosMultiple = {};

  final List<String> _areasFiltro = [
    'TODOS',
    'PRODUCCION VETERINARIA',
    'PRODUCCION HUMANA',
    'PRODUCCION BIOLOGICOS',
    'PLANTA EL CARMEN',
  ];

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

  Future<void> _cargarDatos() async {
    try {
      var recursos = await _recursosService.getRecursos(
        widget.orden.docentryOrden,
      );
      if (mounted) {
        setState(() {
          _recursosOrden = recursos;
          _isLoadingRecursos = false;
        });
      }
    } catch (e) {
      print("Error cargando recursos: $e");
      if (mounted) setState(() => _isLoadingRecursos = false);
    }
    _cargarEquipoAsignado();
  }

  Future<void> _cargarListasOperarios() async {
    try {
      var ops = await _asignacionesService.getOperariosDisponibles();
      if (mounted) setState(() => _operariosDisponibles = ops);
    } catch (e) {
      print("Error cargando operarios: $e");
    }
  }

  Future<void> _cargarEquipoAsignado() async {
    try {
      var equipo = await _asignacionesService.getAsignados(
        widget.orden.docentryOrden,
      );
      if (mounted) setState(() => _equipoAsignado = equipo);
    } catch (e) {
      print("Error cargando equipo: $e");
    }
  }

  Future<void> _asignarOperario() async {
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

    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    // LÓGICA DE COMBINACIÓN FECHA + HORA
    final DateTime fechaCompleta = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    bool allSuccess = true;
    // Formato ISO 8601 completo para C#
    String fechaParaBackend = fechaCompleta.toIso8601String();

    for (var cedula in seleccionadas) {
      bool exito = await _asignacionesService.asignarOperario(
        cedula,
        widget.cedulaSupervisor,
        widget.orden.docentryOrden,
        _actividadController.text.trim(),
        fechaParaBackend,
      );
      if (!exito) allSuccess = false;
    }

    if (mounted) {
      Navigator.pop(context); // Cerrar loading

      if (allSuccess) {
        _cargarEquipoAsignado();
        _actividadController.clear();
        setState(() {
          _selectedOperario = null;
          _selectedOperariosMultiple.clear();
        });
        Navigator.pop(context); // Cerrar modal de asignación

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Asignado correctamente"),
            backgroundColor: AppColors.success,
          ),
        );

        // Si estábamos en la tab de recursos, cambiar a la de personal para ver el cambio
        if (_tabController.index == 0) {
          _tabController.animateTo(1);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error al guardar algunos registros."),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // --- MODAL MODIFICADO PARA ACEPTAR ACTIVIDAD POR DEFECTO ---
  void _mostrarModalAsignacion({String? actividadPredefinida}) {
    setState(() {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now(); // Resetear hora
      _selectedOperariosMultiple.clear(); // Limpiar selecciones previas
    });

    // Si viene una actividad (nombre del recurso), la ponemos en el controlador
    if (actividadPredefinida != null) {
      _actividadController.text = actividadPredefinida;
    } else {
      _actividadController.clear();
    }

    final TextEditingController searchController = TextEditingController();

    String filtroAreaActual = 'TODOS';
    try {
      filtroAreaActual = _areasFiltro.firstWhere(
        (area) => area.toUpperCase() == widget.areaSupervisor.toUpperCase(),
        orElse: () => 'TODOS',
      );
    } catch (e) {
      filtroAreaActual = 'TODOS';
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          List<dynamic> filteredOperarios() {
            return _operariosDisponibles.where((op) {
              final q = searchController.text.trim().toLowerCase();
              final nombre = (op['Nombre'] ?? op['nombre'] ?? '')
                  .toString()
                  .toLowerCase();
              final cedula = (op['Cedula'] ?? op['cedula'] ?? '')
                  .toString()
                  .toLowerCase();
              final areaOp = (op['Area'] ?? op['area'] ?? '').toString();

              final matchTexto =
                  q.isEmpty || nombre.contains(q) || cedula.contains(q);
              bool matchArea = true;
              if (filtroAreaActual != 'TODOS') {
                matchArea =
                    areaOp.toUpperCase().contains(
                      filtroAreaActual.toUpperCase(),
                    ) ||
                    filtroAreaActual.toUpperCase().contains(
                      areaOp.toUpperCase(),
                    );
              }
              return matchTexto && matchArea;
            }).toList();
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              actividadPredefinida != null
                  ? "Asignar a Recurso"
                  : "Asignar Actividad",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: AppColors.farbioBlue,
              ),
            ),
            content: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- FECHA Y HORA (NUEVO DISEÑO) ---
                  const Text(
                    "Fecha y Hora de Inicio:",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      // 1. Selector de FECHA
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: context,
                              locale: const Locale('es', 'ES'),
                              initialDate: _selectedDate,
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 30),
                              ),
                              lastDate: DateTime(2050),
                            );
                            if (d != null)
                              setModalState(() => _selectedDate = d);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(_selectedDate),
                                  style: const TextStyle(fontSize: 13),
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
                      ),
                      const SizedBox(width: 10),
                      // 2. Selector de HORA (NUEVO)
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final t = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                              initialEntryMode: TimePickerEntryMode.input,
                              builder: (context, child) {
                                return Localizations.override(
                                  context: context,
                                  locale: const Locale('es', 'ES'),
                                  child: MediaQuery(
                                    data: MediaQuery.of(
                                      context,
                                    ).copyWith(alwaysUse24HourFormat: true),
                                    child: child!,
                                  ),
                                );
                              },
                            );
                            if (t != null)
                              setModalState(() => _selectedTime = t);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedTime.format(
                                    context,
                                  ), // Muestra hora local
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: AppColors.farbioBlue,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // FILTROS
                  const Text(
                    "Filtrar Operarios:",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 20,
                              color: Colors.grey,
                            ),
                            hintText: "Buscar...",
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: filtroAreaActual,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.grey,
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                              dropdownColor: Colors.white,
                              items: _areasFiltro.map((String area) {
                                return DropdownMenuItem<String>(
                                  value: area,
                                  child: Text(
                                    area,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setModalState(() => filtroAreaActual = val);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // LISTA
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: Builder(
                      builder: (context) {
                        final list = filteredOperarios();
                        if (list.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text(
                                "No se encontraron operarios",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          );
                        }
                        return Scrollbar(
                          thumbVisibility: true,
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: list.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                            ),
                            itemBuilder: (ctx, i) {
                              final op = list[i];
                              final ced = (op['Cedula'] ?? op['cedula'])
                                  .toString();
                              final nombre = (op['Nombre'] ?? op['nombre'])
                                  .toString();
                              final area = (op['Area'] ?? op['area'] ?? '')
                                  .toString();
                              final isSelected = _selectedOperariosMultiple
                                  .contains(ced);

                              return InkWell(
                                onTap: () => setModalState(() {
                                  if (isSelected)
                                    _selectedOperariosMultiple.remove(ced);
                                  else
                                    _selectedOperariosMultiple.add(ced);
                                }),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: isSelected,
                                        activeColor: AppColors.farbioBlue,
                                        onChanged: (v) => setModalState(() {
                                          if (v == true)
                                            _selectedOperariosMultiple.add(ced);
                                          else
                                            _selectedOperariosMultiple.remove(
                                              ced,
                                            );
                                        }),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              nombre,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  ced,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                if (area.isNotEmpty) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.blue.shade50,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      area,
                                                      style: TextStyle(
                                                        fontSize: 9,
                                                        color: Colors
                                                            .blue
                                                            .shade800,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // INPUT ACTIVIDAD
                  Text(
                    actividadPredefinida != null
                        ? "Recurso / Máquina:"
                        : "Actividad:",
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _actividadController,
                    decoration: InputDecoration(
                      hintText: "Ej: Pesaje, Limpieza",
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: actividadPredefinida != null,
                      fillColor: actividadPredefinida != null
                          ? Colors.grey.shade100
                          : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Cancelar",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: _asignarOperario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.farbioBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: const Text("Guardar"),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      searchController.dispose();
    });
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
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${widget.orden.codigoProducto} | ${widget.orden.producto}",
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
                    _info("Lote", widget.orden.lote),
                    _info("Almacén", widget.orden.almacen),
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
              onPressed: () => _mostrarModalAsignacion(),
              label: const Text(
                "Asignar Actividad",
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
    if (_isLoadingRecursos) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_recursosOrden.isEmpty) {
      return const Center(child: Text("No hay recursos asignados."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _recursosOrden.length,
      itemBuilder: (context, index) {
        final recurso = _recursosOrden[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Icon(
              Icons.settings,
              color: recurso.estaActivo ? AppColors.success : Colors.grey,
              size: 32,
            ),
            title: Text(
              "${recurso.codigo}: ${recurso.nombre}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              recurso.unidad,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.farbioBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(80, 36),
              ),
              onPressed: () {
                _mostrarModalAsignacion(actividadPredefinida: recurso.nombre);
              },
              child: const Text(
                "ASIGNAR",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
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
      itemBuilder: (context, index) {
        final op = _equipoAsignado[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.farbioBlue.withOpacity(0.2),
              child: const Icon(
                Icons.person,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            title: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                "${op['nombreOperario']} - ${op['areaOperario']}",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            subtitle: Text(
              "${op['actividad']}  ─  ${DateFormat('EEEE, d MMMM yyyy HH:mm', 'es_ES').format(DateTime.parse(op['fechaAsignacion']))}",
              style: const TextStyle(
                fontSize: 14,
                color: Color.fromARGB(255, 114, 114, 114),
              ),
            ),
            trailing: const Text(
              "Asignado",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ),
        );
      },
    );
  }
}
