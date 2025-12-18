import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/orden_produccion.dart'; 
import '../../../services/ordenes_service.dart';
import 'detalle_orden_view.dart';

class OrdenView extends StatefulWidget {
  final String cedulaSupervisor;
  const OrdenView({super.key, required this.cedulaSupervisor});

  @override
  State<OrdenView> createState() => _OrdenViewState();
}

class _OrdenViewState extends State<OrdenView> {
  final OrdenesService _ordenesService = OrdenesService();
  late Future<List<OrdenProduccion>> _ordenesFuture;

  @override
  void initState() {
    super.initState();
    _cargarOrdenes();
  }

  void _cargarOrdenes() {
    setState(() {
      _ordenesFuture = _ordenesService.getOrdenes();
    });
  }

  @override
  Widget build(BuildContext context) {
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
          // physics: const NeverScrollableScrollPhysics(),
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
            builder: (context) => DetalleOrdenView(orden: orden, cedulaSupervisor: widget.cedulaSupervisor )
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