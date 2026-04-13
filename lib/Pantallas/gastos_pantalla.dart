import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Modelo/gasto.dart';
import '../tema/app_theme.dart';
import '../tema/app_constants.dart';
import '../widgets/stat_card.dart';
import '../widgets/gasto_card.dart';
import 'agregar_gasto_pantalla.dart';
import 'login_pantalla.dart';

class GastosPantalla extends StatefulWidget {
  final String usuarioActual;

  const GastosPantalla({super.key, required this.usuarioActual});

  @override
  State<GastosPantalla> createState() => _GastosPantallaState();
}

class _GastosPantallaState extends State<GastosPantalla>
    with SingleTickerProviderStateMixin {
  late Box<Gasto> gastosBox;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    gastosBox = Hive.box<Gasto>('gastosBox');
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  List<Gasto> _getGastosUsuario() {
    return gastosBox.values
        .where((g) => g.idUsuario == widget.usuarioActual)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  double _getTotalGastos(List<Gasto> gastos) {
    return gastos.fold(0.0, (sum, g) => sum + g.monto);
  }

  String _getCategoriaMasUsada(List<Gasto> gastos) {
    if (gastos.isEmpty) return '-';
    final conteo = <String, int>{};
    for (var g in gastos) {
      conteo[g.categoria] = (conteo[g.categoria] ?? 0) + 1;
    }
    return conteo.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double _getGastosEsteMes(List<Gasto> gastos) {
    final ahora = DateTime.now();
    return gastos
        .where((g) => g.fecha.month == ahora.month && g.fecha.year == ahora.year)
        .fold(0.0, (sum, g) => sum + g.monto);
  }

  Future<void> abrirAgregarGasto() async {
    final resultado = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AgregarGastoPantalla(idUsuario: widget.usuarioActual),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    if (resultado != null && resultado is Gasto) {
      gastosBox.add(resultado);
      setState(() {});
    }
  }

  void _cerrarSesion() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPantalla()),
                (route) => false,
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ──── Header ────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: AppTheme.radiusMd,
                      ),
                      child: Center(
                        child: Text(
                          widget.usuarioActual[0].toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Hola! 👋',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            widget.usuarioActual,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _cerrarSesion,
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: AppTheme.radiusMd,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ──── Contenido ────
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: gastosBox.listenable(),
                  builder: (context, Box<Gasto> box, _) {
                    final gastos = _getGastosUsuario();
                    final total = _getTotalGastos(gastos);
                    final mesActual = _getGastosEsteMes(gastos);
                    final catTop = _getCategoriaMasUsada(gastos);

                    return CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        // ──── Dashboard Stats ────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: Column(
                              children: [
                                // Total grande
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: AppTheme.radiusLg,
                                    boxShadow: AppTheme.glowShadow,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Total Gastado',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        AppConstants.formatMoneda(total),
                                        style: GoogleFonts.poppins(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Stats menores
                                Row(
                                  children: [
                                    Expanded(
                                      child: StatCard(
                                        title: 'Este Mes',
                                        value:
                                            AppConstants.formatMoneda(mesActual),
                                        icon: Icons.calendar_month_rounded,
                                        color: AppTheme.primaryTeal,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatCard(
                                        title: 'Registros',
                                        value: '${gastos.length}',
                                        icon: Icons.receipt_long_rounded,
                                        color: AppTheme.accentPurple,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatCard(
                                        title: 'Top Categoría',
                                        value: catTop,
                                        icon: Icons.category_rounded,
                                        color: AppTheme.accentPink,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ──── Título sección gastos ────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                            child: Row(
                              children: [
                                Text(
                                  'Mis Gastos',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                                    borderRadius: AppTheme.radiusFull,
                                  ),
                                  child: Text(
                                    '${gastos.length} registros',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppTheme.primaryGreen,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ──── Lista de gastos ────
                        if (gastos.isEmpty)
                          SliverFillRemaining(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardDark.withValues(alpha: 0.5),
                                      borderRadius: AppTheme.radiusFull,
                                    ),
                                    child: const Icon(
                                      Icons.receipt_long_rounded,
                                      size: 48,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Sin gastos aún',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Toca + para agregar tu primer gasto',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final gasto = gastos[index];
                                return GastoCard(
                                  gasto: gasto,
                                  onDelete: () {
                                    gasto.delete();
                                    setState(() {});
                                  },
                                );
                              },
                              childCount: gastos.length,
                            ),
                          ),

                        // Espacio inferior para el FAB
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 80),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: AppTheme.radiusLg,
          boxShadow: AppTheme.glowShadow,
        ),
        child: FloatingActionButton(
          onPressed: abrirAgregarGasto,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, size: 28, color: Colors.black),
        ),
      ),
    );
  }
}
