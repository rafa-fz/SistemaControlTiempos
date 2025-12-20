import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/orden_produccion.dart'; 
import '../../../services/ordenes_service.dart';
import 'detalle_orden_view.dart';

class OrdenView extends StatefulWidget {
  final String cedulaSupervisor;
  final String areaSupervisor;
  
  const OrdenView({
    super.key, 
    required this.cedulaSupervisor, 
    required this.areaSupervisor
  });

  @override
  State<OrdenView> createState() => _OrdenViewState();
}

class _OrdenViewState extends State<OrdenView> {
  final OrdenesService _ordenesService = OrdenesService();
  
  List<OrdenProduccion> _listaOrdenes = [];
  List<OrdenProduccion> _ordenesFiltradas = [];
  bool _cargando = true;
  String _busquedaTexto = ''; 

  @override
  void initState() {
    super.initState();
    _cargarOrdenes();
  }

  Future<void> _cargarOrdenes() async {
    try {
      final ordenes = await _ordenesService.getOrdenes();
      if (!mounted) return;
      setState(() {
        _listaOrdenes = ordenes;
        _aplicarFiltros(); 
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
    }
  }

  void _aplicarFiltros() {
    setState(() {
      _ordenesFiltradas = _listaOrdenes.where((orden) {
        
        // --- 1. FILTRO DE ÁREA ---
        bool coincideArea = true;
        
        // Verificamos si hay que filtrar (Si no es 'Todas' ni 'TODOS')
        if (widget.areaSupervisor != 'Todas' && widget.areaSupervisor != 'TODOS') {
           
           String areaOrden = orden.almacen;
           String areaSuper = widget.areaSupervisor;

           // --- LÓGICA ESPECIAL PARA "EL CARMEN" ---
           if (areaSuper == "PLANTA EL CARMEN" && areaOrden.contains("EL CARMEN")) {
              coincideArea = true;
           } 
           // --- LÓGICA GENERAL (Veterinaria, Humana, etc.) ---
           else {
              coincideArea = areaOrden == areaSuper;
           }
        }

        // --- 2. FILTRO DE TEXTO (Buscador manual) ---
        bool coincideTexto = true;
        if (_busquedaTexto.isNotEmpty) {
          String q = _busquedaTexto.toLowerCase();
          coincideTexto = orden.producto.toString().toLowerCase().contains(q) || 
                          orden.numeroOrden.toString().toLowerCase().contains(q) ||
                          orden.codigoProducto.toString().toLowerCase().contains(q);
        }

        return coincideArea && coincideTexto;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- BARRA DE BÚSQUEDA ---
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar orden, producto...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            onChanged: (texto) {
              _busquedaTexto = texto;
              _aplicarFiltros();
            },
          ),
        ),

        // --- LISTA DE ÓRDENES ---
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _cargarOrdenes,
                  child: _ordenesFiltradas.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.assignment_outlined, size: 50, color: Colors.grey),
                                const SizedBox(height: 10),
                                Text(
                                  'No hay órdenes visibles para:\n${widget.areaSupervisor}',
                                  style: const TextStyle(color: Colors.grey),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _ordenesFiltradas.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final orden = _ordenesFiltradas[index];
                            return _buildOrdenCard(orden);
                          },
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildOrdenCard(OrdenProduccion orden) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(
            builder: (context) => DetalleOrdenView(
              orden: orden, 
              cedulaSupervisor: widget.cedulaSupervisor, 
              areaSupervisor: widget.areaSupervisor
            )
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
                      Text("${orden.codigoProducto} | ${orden.producto}", style: GoogleFonts.inter(fontSize: 16, color: AppColors.textPrimary)),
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