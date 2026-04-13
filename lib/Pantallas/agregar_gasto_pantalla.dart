import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Modelo/gasto.dart';
import '../tema/app_theme.dart';
import '../tema/app_constants.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class AgregarGastoPantalla extends StatefulWidget {
  final String idUsuario;

  const AgregarGastoPantalla({super.key, required this.idUsuario});

  @override
  State<AgregarGastoPantalla> createState() => _AgregarGastoPantallaState();
}

class _AgregarGastoPantallaState extends State<AgregarGastoPantalla>
    with SingleTickerProviderStateMixin {
  final TextEditingController _conceptoController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();

  String? _categoriaSeleccion;
  DateTime _fechaSeleccionada = DateTime.now();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _conceptoController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.black,
              surface: AppTheme.surfaceDark,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (fecha != null) {
      setState(() => _fechaSeleccionada = fecha);
    }
  }

  void _guardarGasto() {
    final concepto = _conceptoController.text.trim();
    final montoTexto = _montoController.text.trim();

    if (concepto.isEmpty) {
      _showError('Ingresa el concepto del gasto');
      return;
    }

    if (montoTexto.isEmpty) {
      _showError('Ingresa el monto');
      return;
    }

    final double? monto = double.tryParse(montoTexto);
    if (monto == null || monto <= 0) {
      _showError('Ingresa un monto válido');
      return;
    }

    if (_categoriaSeleccion == null) {
      _showError('Selecciona una categoría');
      return;
    }

    final gasto = Gasto(
      concepto: concepto,
      monto: monto,
      categoria: _categoriaSeleccion!,
      fecha: _fechaSeleccionada,
      idUsuario: widget.idUsuario,
    );

    Navigator.pop(context, gasto);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_rounded, color: AppTheme.warningOrange),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.cardLight,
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
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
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
                          Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Nuevo Gasto',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // ──── Formulario ────
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ──── Monto grande ────
                        GlassContainer(
                          child: Column(
                            children: [
                              Text(
                                'Monto',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      'S/.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: _montoController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: '0.00',
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: 36,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textMuted,
                                        ),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        filled: false,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ──── Concepto ────
                        Text(
                          'Detalles',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _conceptoController,
                          style:
                              GoogleFonts.poppins(color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            labelText: 'Concepto del gasto',
                            prefixIcon: Icon(Icons.description_rounded),
                          ),
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 16),

                        // ──── Fecha ────
                        GestureDetector(
                          onTap: _seleccionarFecha,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: AppTheme.cardDark.withValues(alpha: 0.5),
                              borderRadius: AppTheme.radiusMd,
                              border: Border.all(
                                color: AppTheme.textMuted.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    color: AppTheme.textSecondary, size: 20),
                                const SizedBox(width: 14),
                                Text(
                                  AppConstants.formatFecha(_fechaSeleccionada),
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.edit_calendar_rounded,
                                    color: AppTheme.primaryGreen, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ──── Categoría ────
                        Text(
                          'Categoría',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: AppConstants.categorias.map((cat) {
                            final isSelected = _categoriaSeleccion == cat;
                            final color = AppConstants.getCategoryColor(cat);
                            final icon = AppConstants.getCategoryIcon(cat);

                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _categoriaSeleccion = cat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? color.withValues(alpha: 0.2)
                                      : AppTheme.cardDark.withValues(alpha: 0.5),
                                  borderRadius: AppTheme.radiusMd,
                                  border: Border.all(
                                    color: isSelected
                                        ? color
                                        : AppTheme.textMuted.withValues(alpha: 0.2),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: color.withValues(alpha: 0.2),
                                            blurRadius: 12,
                                          )
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon,
                                        size: 18,
                                        color:
                                            isSelected ? color : AppTheme.textMuted),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? color
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),

                        // ──── Botón Guardar ────
                        GradientButton(
                          text: 'Guardar Gasto',
                          icon: Icons.save_rounded,
                          onPressed: _guardarGasto,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
