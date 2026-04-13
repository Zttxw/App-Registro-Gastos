import 'package:flutter/material.dart';

class AppConstants {
  // ──── Categorías con íconos y colores ────
  static const Map<String, IconData> categoryIcons = {
    'Comida': Icons.restaurant_rounded,
    'Transporte': Icons.directions_car_rounded,
    'Entretenimiento': Icons.movie_rounded,
    'Servicios': Icons.build_rounded,
    'Salud': Icons.favorite_rounded,
    'Educación': Icons.school_rounded,
    'Compras': Icons.shopping_bag_rounded,
    'Otros': Icons.more_horiz_rounded,
  };

  static const Map<String, Color> categoryColors = {
    'Comida': Color(0xFFFF6B6B),
    'Transporte': Color(0xFF4ECDC4),
    'Entretenimiento': Color(0xFFFFE66D),
    'Servicios': Color(0xFF95E1D3),
    'Salud': Color(0xFFFF8A80),
    'Educación': Color(0xFF82B1FF),
    'Compras': Color(0xFFB388FF),
    'Otros': Color(0xFF90A4AE),
  };

  static List<String> get categorias => categoryIcons.keys.toList();

  static IconData getCategoryIcon(String category) {
    return categoryIcons[category] ?? Icons.more_horiz_rounded;
  }

  static Color getCategoryColor(String category) {
    return categoryColors[category] ?? const Color(0xFF90A4AE);
  }

  // ──── Duraciones de animación ────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animVerySlow = Duration(milliseconds: 800);

  // ──── Meses en español ────
  static const List<String> meses = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  static String formatFecha(DateTime fecha) {
    return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
  }

  static String formatMoneda(double monto) {
    return 'S/. ${monto.toStringAsFixed(2)}';
  }
}
