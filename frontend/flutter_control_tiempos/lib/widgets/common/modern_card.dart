import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final bool showBorder;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.gradient,
    this.onTap,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // CORRECCIÓN 1: Usamos 'background' (blanco) en lugar de 'cardLight'
          color: gradient == null ? (color ?? AppColors.background) : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          // CORRECCIÓN 2: Usamos 'cardBorder' en lugar de 'border'
          border: showBorder
              ? Border.all(color: AppColors.cardBorder, width: 1)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}