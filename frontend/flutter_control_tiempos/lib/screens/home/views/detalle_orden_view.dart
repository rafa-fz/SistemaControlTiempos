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
  final String areaSupervisor; // Recibimos el área del supervisor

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

  late Future<List<Recurso>> _recursosFuture;
  List<dynamic> _operariosDisponibles = [];
  List<dynamic> _equipoAsignado = [];

  String? _selectedOperario;
  DateTime _selectedDate = DateTime.now();
  final Set<String> _selectedOperariosMultiple = {};

  // --- 1. LISTA FIJA DEFINIDA POR TI ---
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
      // Cargamos operarios, pero NO sobrescribimos la lista _areasFiltro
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

    bool allSuccess = true;
    String fechaParaBackend = DateFormat(
      "yyyy-MM-dd'T'HH:mm:ss.SSS",
    ).format(_selectedDate);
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

  // --- MODAL CORREGIDO ---
  void _mostrarModalAsignacion() {
    setState(() => _selectedDate = DateTime.now());

    final TextEditingController searchController = TextEditingController();

    // --- 2. LÓGICA DE SELECCIÓN POR DEFECTO ---
    // Buscamos si el área del supervisor coincide con alguna de la lista (ignorando mayúsculas/minúsculas)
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
          // Lógica de filtrado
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

              // Filtro Texto
              final matchTexto =
                  q.isEmpty || nombre.contains(q) || cedula.contains(q);

              // Filtro Área (Comparación laxa)
              bool matchArea = true;
              if (filtroAreaActual != 'TODOS') {
                // Comparamos ignorando mayúsculas/minúsculas y espacios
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
              "Asignar Actividad",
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
                  // FECHA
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
                        lastDate: DateTime(2050),
                      );
                      if (d != null) setModalState(() => _selectedDate = d);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd / MMM / yyyy').format(_selectedDate),
                          ),
                          const Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: AppColors.farbioBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- FILTROS ---
                  Text(
                    "Filtrar Operarios:",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      // BUSCADOR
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
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.farbioBlue,
                              ),
                            ),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // --- 3. DROPDOWN STYLING ---
                      Expanded(
                        flex:
                            4, // Le di un poco más de espacio para que quepa el texto largo
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white, // FONDO BLANCO
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ), // BORDE DELGADO
                            borderRadius: BorderRadius.circular(
                              10,
                            ), // REDONDEADO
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
                                if (val != null) {
                                  setModalState(() => filtroAreaActual = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // LISTA DE RESULTADOS
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: Builder(
                      builder: (context) {
                        final list = filteredOperarios();
                        if (list.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Text(
                                "No hay operarios en:\n$filtroAreaActual",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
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
                    "Actvidad:",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _actividadController,
                    decoration: InputDecoration(
                      // labelText: "Actividad",
                      hintText: "Ej: Pesaje, Limpieza",
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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

  // ... (Resto de métodos iguales: _toggleTiempo, build principal, etc.)

  // Future<void> _toggleTiempo(String codigoRecurso) async {
  //   try {
  //     await _recursosService.registrarTiempo(codigoRecurso);
  //     _cargarDatos();
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
  //   }
  // }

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
              onPressed: _mostrarModalAsignacion,
              label: const Text(
                "Asignar Actvidad",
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
                // trailing: ElevatedButton(
                //   onPressed: () => _toggleTiempo(r.codigo.toString()),
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: r.estaActivo
                //         ? Colors.white
                //         : AppColors.farbioBlue,
                //   ),
                // child: Text("ASIGNAR", style: TextStyle(color: r.estaActivo ? AppColors.farbioBlue : Colors.white)),
                // ),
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
        String fecha = "";
        if (op['HoraInicio'] != null || op['horaInicio'] != null) {
          DateTime f = DateTime.parse(op['HoraInicio'] ?? op['horaInicio']);
          fecha = DateFormat('dd/MM/yyyy').format(f);
        }
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.farbioBlue.withOpacity(0.2),
              child: const Icon(Icons.person, color: AppColors.primary),
            ),
            title: Text(
              "${op['Nombre'] ?? op['nombre']} - ${op['area'] ?? op['Area']}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "${op['Actividad'] ?? op['actividad']} - $fecha",
              style: const TextStyle(fontSize: 14),
            ),
            trailing: Text(
              "Asignado",
              style: const TextStyle(
                fontSize: 14,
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
