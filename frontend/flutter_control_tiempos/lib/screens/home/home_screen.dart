import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; 
import 'package:intl/date_symbol_data_local.dart'; 

// IMPORTACIONES (Asegúrate que estas rutas sigan bien)
import '../../core/constants/app_colors.dart';
import '../../models/orden_produccion.dart'; 
import '../../services/ordenes_service.dart';
import '../ordenes/detalle_orden_screen.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OrdenesService _ordenesService = OrdenesService();
  late Future<List<OrdenProduccion>> _ordenesFuture;
  
  // --- VARIABLE NUEVA PARA CONTROLAR EL ERROR ---
  bool _idiomaListo = false; 

  @override
  void initState() {
    super.initState();
    
    // --- CORRECCIÓN DEL ERROR ---
    // Esperamos a que cargue el español antes de decir que está listo
    initializeDateFormatting('es_ES', null).then((_) {
      if (mounted) {
        setState(() {
          _idiomaListo = true;
        });
      }
    });

    _cargarOrdenes();
  }

  void _cargarOrdenes() {
    setState(() {
      _ordenesFuture = _ordenesService.getOrdenes();
    });
  }

  @override
  Widget build(BuildContext context) {
    // --- CORRECCIÓN: Si el idioma no está listo, mostramos carga ---
    if (!_idiomaListo) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 24,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_farbio.png', 
              height: 32,
              errorBuilder: (c, e, s) => const Icon(Icons.factory, color: Colors.blue), // Protección por si falla la imagen
            ),
            const SizedBox(width: 16),
            Container(width: 1, height: 24, color: AppColors.cardBorder),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Planificación', style: GoogleFonts.inter(color: AppColors.farbioBlue, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Supervisor de Producción', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary), 
            onPressed: _cargarOrdenes
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textSecondary, size: kToolbarHeight * 0.7), 
            onPressed: () => Navigator.pushReplacementNamed(context, '/')
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. CALENDARIO DE PLANIFICACIÓN
            Text("Calendario de Producción", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            _buildCalendarWidget(),
            
            const SizedBox(height: 32),

            // 2. LISTA DE ÓRDENES ACTIVAS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Órdenes en Curso", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 16),
            _buildOrdersListReal(),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarWidget() {
    DateTime now = DateTime.now();
    DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    // Ahora es seguro llamar a esto porque validamos _idiomaListo arriba
    String monthTitle = DateFormat('MMMM yyyy', 'es_ES').format(now);
    monthTitle = monthTitle[0].toUpperCase() + monthTitle.substring(1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300), 
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.chevron_left, color: Colors.black54),
              Text(
                monthTitle, 
                style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)
              ),
              const Icon(Icons.chevron_right, color: Colors.black54),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["L", "M", "M", "J", "V", "S", "D"]
                .map((e) => Expanded(
                      child: Center(
                        child: Text(e, 
                          style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)
                        )
                      )
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              DateTime dayDate = startOfWeek.add(Duration(days: index));
              bool isToday = dayDate.day == now.day && 
                             dayDate.month == now.month && 
                             dayDate.year == now.year;

              return _buildDayCell(dayDate.day.toString(), isToday);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(String day, bool isSelected) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 35, 
            height: 35,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.farbioBlue : Colors.transparent, 
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black, 
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersListReal() {
    return FutureBuilder<List<OrdenProduccion>>(
      future: _ordenesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay órdenes programadas.'));
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final orden = snapshot.data![index];
            return _buildOrdenCard(orden);
          },
        );
      },
    );
  }

  Widget _buildOrdenCard(OrdenProduccion orden) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(
            builder: (context) => DetalleOrdenScreen(orden: orden)
          )
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: orden.estado == "EN_PROCESO" ? AppColors.success : AppColors.farbioBlue,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(orden.numeroOrden, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (orden.estado == "EN_PROCESO" ? AppColors.success : AppColors.textLight).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(orden.estado, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: orden.estado == "EN_PROCESO" ? AppColors.success : AppColors.textSecondary)),
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text("${orden.codigoProducto} - ${orden.producto}", style: GoogleFonts.inter(fontSize: 16, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text("${orden.cantidad} Unid.", style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                          const SizedBox(width: 16),
                          Icon(Icons.group_outlined, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text("${orden.operariosAsignados} Asignados", style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: Icon(Icons.chevron_right, color: AppColors.cardBorder),
              )
            ],
          ),
        ),
      ),
    );
  }
}