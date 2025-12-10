import 'package:flutter/material.dart';

class AppColors {
  // --- COLORES OFICIALES FARBIOPHARMA ---
  static const Color farbioRed = Color(0xFFE42313);  // Rojo Farbio
  static const Color farbioBlue = Color(0xFF000B8C); // Azul Farbio

  // --- ROLES DE COLOR EN LA UI ---
  static const Color primary = farbioBlue;
  static const Color primaryDark = Color(0xFF000766);
  
  static const Color secondary = farbioRed;
  static const Color accent = farbioRed;

  // --- COLORES NEUTROS ---
  static const Color background = Color(0xFFFFFFFF);   
  static const Color surface = Color(0xFFF8FAFC);      
  static const Color cardBorder = Color(0xFFE2E8F0);   
  
  static const Color textPrimary = Color(0xFF0F172A);  
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);    

  // --- ESTADOS ---
  static const Color success = Color(0xFF10B981);      
  static const Color warning = Color(0xFFF59E0B);      
  static const Color error = Color(0xFFEF4444);        

  // --- COMPATIBILIDAD (Agrega esto para corregir tus errores) ---
  
  // 1. backgroundLight: Lo hacemos igual al "surface" (Gris muy claro)
  static const Color backgroundLight = surface; 

  // 2. primaryGradient: Un degradado elegante usando el Azul Farbio
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [farbioBlue, Color(0xFF004E92)], // Azul Farbio -> Azul más claro
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}