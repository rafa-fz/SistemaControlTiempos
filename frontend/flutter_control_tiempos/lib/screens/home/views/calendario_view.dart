import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/evento_calendario.dart';
import '../../../../services/asignaciones_service.dart';

class CalendarioView extends StatefulWidget {
  final String cedulaSupervisor; // <--- NUEVO: Recibimos el área
  final String areaSupervisor;

  const CalendarioView({
    super.key,
    required this.cedulaSupervisor,
    required this.areaSupervisor,
  });

  @override
  State<CalendarioView> createState() => _CalendarioViewState();
}

class _CalendarioViewState extends State<CalendarioView> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<EventoCalendario>> _kEventSource = {};
  bool _isLoading = false;

  final AsignacionesService _asignacionesService = AsignacionesService();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _cargarEventosDelMes(_focusedDay.month, _focusedDay.year);
  }

  Future<void> _cargarEventosDelMes(int mes, int anio) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Pasamos el área del supervisor al servicio
      final eventos = await _asignacionesService.getEventosPorMes(
        mes,
        anio,
        widget.areaSupervisor,
      );

      Map<DateTime, List<EventoCalendario>> nuevosEventos = {};

      for (var evento in eventos) {
        final fechaNormalizada = DateTime.utc(
          evento.fecha.year,
          evento.fecha.month,
          evento.fecha.day,
        );
        if (nuevosEventos[fechaNormalizada] == null) {
          nuevosEventos[fechaNormalizada] = [];
        }
        nuevosEventos[fechaNormalizada]!.add(evento);
      }

      if (!mounted) return;
      setState(() {
        _kEventSource = nuevosEventos;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      print("Error cargando eventos: $e");
    }
  }

  List<EventoCalendario> _getEventsForDay(DateTime day) {
    // TableCalendar usa UTC internamente a veces, aseguramos consistencia
    final normalizedDate = DateTime.utc(day.year, day.month, day.day);
    return _kEventSource[normalizedDate] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    // Obtener eventos para el día seleccionado (se recalcula en cada build cuando cambia _selectedDay)
    final eventosSeleccionados = _getEventsForDay(_selectedDay ?? _focusedDay);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(minHeight: 2),

          TableCalendar<EventoCalendario>(
            firstDay: DateTime.utc(2025, 1, 1),
            lastDay: DateTime.utc(2050, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,

            headerStyle: HeaderStyle(
              titleCentered: true,
              formatButtonVisible: false,
              titleTextStyle: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),

            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },

            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
              _cargarEventosDelMes(focusedDay.month, focusedDay.year);
            },

            eventLoader: _getEventsForDay,
          ),

          const SizedBox(height: 20),
          const Divider(),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.list_alt, color: Colors.grey[700]),
                const SizedBox(width: 10),
                Text(
                  _selectedDay != null
                      ? "Asignaciones del ${DateFormat('dd/MM/yyyy').format(_selectedDay!)}"
                      : "Seleccione un día",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Lista de asignaciones, integrada en el mismo scroll (shrinkWrap + no scroll independiente)
          if (eventosSeleccionados.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 40, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  Text(
                    "Sin asignaciones",
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: eventosSeleccionados.length,
              itemBuilder: (context, index) {
                final evento = eventosSeleccionados[index];
                return Container(
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border(
                      left: BorderSide(color: Colors.indigo, width: 6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      "Orden #${evento.docnumOrden} - ${evento.actividad}",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      "${evento.descripcionProducto} (${evento.nombreOperario} - ${evento.areaOperario})",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "Asignado por: ${evento.asignadoPor}",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    onTap: () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (context) => DetalleOrdenView(
                      //       orden: orden,
                      //       cedulaSupervisor: widget.cedulaSupervisor,
                      //     ),
                      //   ),
                      // );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
