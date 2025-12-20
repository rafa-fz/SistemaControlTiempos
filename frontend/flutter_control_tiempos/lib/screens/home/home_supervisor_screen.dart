import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'views/calendario_view.dart';
import 'views/orden_view.dart';

class HomeSupervisorScreen extends StatefulWidget {
  final String cedula;
  final String nombre;
  final String cargo;
  final String area;

  const HomeSupervisorScreen({
    super.key,
    required this.cedula,
    required this.nombre,
    required this.cargo,
    required this.area,
  });

  @override
  State<HomeSupervisorScreen> createState() => _HomeSupervisorScreenState();
}

class _HomeSupervisorScreenState extends State<HomeSupervisorScreen> {
  int _selectedIndex = 0; // Controla qué vista se muestra

  // Lista de vistas (Páginas de la derecha)
  List<Widget> get _views => [
    const Center(child: Text("Dashboard Principal")), // Índice 0
    CalendarioView(cedulaSupervisor: widget.cedula, areaSupervisor: widget.area), // Índice 1
    OrdenView(cedulaSupervisor: widget.cedula, areaSupervisor: widget.area), // Índice 2
    const Center(child: Text("Personal")), // Índice 3
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Row(
        children: [
          // 1. BARRA LATERAL (SIDEBAR)
          _buildSidebar(),

          // 2. CONTENIDO PRINCIPAL (Variable)
          Expanded(
            child: Column(
              children: [
                _buildTopBar(), // Barra superior con usuario/logout
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child:
                        _views[_selectedIndex], // <--- AQUÍ CAMBIA EL CONTENIDO
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: SIDEBAR ---
  Widget _buildSidebar() {
    return Container(
      width: 250, // Ancho fijo del menú
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Image.asset(
            'assets/images/logo_farbio.png',
            height: 45,
            errorBuilder: (c, e, s) => const Icon(
              Icons.factory,
              color: AppColors.primary,
              size: 50,
            ),
          ),
          const SizedBox(height: 20),

          // Items del Menú
          _buildMenuItem(0, "Dashboard", Icons.dashboard_outlined),
          _buildMenuItem(1, "Calendario", Icons.calendar_month_outlined),
          _buildMenuItem(2, "Órdenes", Icons.assignment_outlined),
          // _buildMenuItem(3, "Personal", Icons.people_outline),

          const Spacer(),

          // Botón Salir
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildMenuItem(
              99,
              "Cerrar Sesión",
              Icons.logout,
              isLogout: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    int index,
    String title,
    IconData icon, {
    bool isLogout = false,
  }) {
    final bool isSelected = _selectedIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isLogout) {
            Navigator.pop(context); // O tu lógica de logout
          } else {
            setState(() => _selectedIndex = index);
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: AppColors.primary.withOpacity(0.2))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected || isLogout ? AppColors.primary : Colors.grey,
                size: 22,
              ),
              const SizedBox(width: 15),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected || isLogout
                      ? AppColors.primary
                      : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET: TOP BAR ---
  Widget _buildTopBar() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _getMenuTitle(_selectedIndex),
            style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.nombre,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.cargo,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getMenuTitle(int index) {
    switch (index) {
      case 0:
        return "Resumen General";
      case 1:
        return "Cronograma de Actividades";
      case 2:
        return "Gestión de Órdenes";
      case 3:
        return "Control de Personal";
      default:
        return "";
    }
  }
}
