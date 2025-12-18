import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // Para formatear fechas si es necesario
import '../../../../core/constants/app_colors.dart';
import '../../../../models/evento_calendario.dart';
import '../../../../services/asignaciones_service.dart'; // Cambiado a AsignacionesService

class CalendarioView extends StatefulWidget {
  const CalendarioView({super.key});

  @override
  State<CalendarioView> createState() => _CalendarioViewState();
}

class _CalendarioViewState extends State<CalendarioView> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  // Mapa de eventos agrupados
  Map<DateTime, List<EventoCalendario>> _kEventSource = {};
  bool _isLoading = false;
  
  // Usamos el servicio de asignaciones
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
      // Llamamos al nuevo método del servicio
      final eventos = await _asignacionesService.getEventosPorMes(mes, anio);
      
      Map<DateTime, List<EventoCalendario>> nuevosEventos = {};
      
      for (var evento in eventos) {
        // Normalizamos la fecha (UTC puro sin hora) para TableCalendar
        final fechaNormalizada = DateTime.utc(evento.fecha.year, evento.fecha.month, evento.fecha.day);
        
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
    return Column(
      children: [
        if (_isLoading) const LinearProgressIndicator(minHeight: 2),

        TableCalendar<EventoCalendario>(
          firstDay: DateTime.utc(2024, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
            titleTextStyle: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          calendarStyle: CalendarStyle(
            selectedDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            todayDecoration: BoxDecoration(color: AppColors.primary.withOpacity(0.5), shape: BoxShape.circle),
            markerDecoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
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
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),

        Expanded(
          child: ValueListenableBuilder<List<EventoCalendario>>(
            valueListenable: ValueNotifier(_getEventsForDay(_selectedDay ?? _focusedDay)),
            builder: (context, value, _) {
              if (value.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 40, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      Text("Sin asignaciones", style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: value.length,
                itemBuilder: (context, index) {
                  final evento = value[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border(left: BorderSide(color: evento.color, width: 6)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0,2))
                      ]
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      title: Text(
                        evento.titulo, 
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(evento.descripcion, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700])),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: evento.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              evento.tipo,
                              style: TextStyle(color: evento.color, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        // Navegación opcional al detalle de la asignación
                        print("ID Asignación: ${evento.id}");
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}