import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Modelo/usuario.dart';
import '../Modelo/gasto.dart';
import '../tema/app_theme.dart';
import '../tema/app_constants.dart';
import '../widgets/glass_container.dart';
import '../widgets/stat_card.dart';
import '../widgets/gradient_button.dart';
import 'login_pantalla.dart';

class AdminPantalla extends StatefulWidget {
  final Usuario usuario;

  const AdminPantalla({super.key, required this.usuario});

  @override
  State<AdminPantalla> createState() => _AdminPantallaState();
}

class _AdminPantallaState extends State<AdminPantalla>
    with SingleTickerProviderStateMixin {
  late Box<Usuario> usuariosBox;
  late Box<Gasto> gastosBox;
  late TabController _tabController;

  final nombreController = TextEditingController();
  final userController = TextEditingController();
  final passController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    usuariosBox = Hive.box<Usuario>('usuariosBox');
    gastosBox = Hive.box<Gasto>('gastosBox');
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    nombreController.dispose();
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  void crearUsuario() {
    final nombre = nombreController.text.trim();
    final username = userController.text.trim();
    final password = passController.text.trim();

    if (nombre.isEmpty || username.isEmpty || password.isEmpty) {
      _showMessage('Completa todos los campos', isError: true);
      return;
    }

    final existe = usuariosBox.values.any((u) => u.username == username);
    if (existe) {
      _showMessage('Ese nombre de usuario ya existe', isError: true);
      return;
    }

    if (password.length < 4) {
      _showMessage('La contraseña debe tener al menos 4 caracteres',
          isError: true);
      return;
    }

    usuariosBox.add(
      Usuario(
        nombre: nombre,
        username: username,
        password: password,
        esAdmin: false,
      ),
    );

    nombreController.clear();
    userController.clear();
    passController.clear();

    setState(() {});
    _showMessage('¡Usuario creado exitosamente!', isError: false);
  }

  Future<void> _eliminarUsuario(int index, Usuario usuario) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text(
            '¿Estás seguro de eliminar a "${usuario.nombre}"?\n\nSe eliminarán también todos sus gastos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Eliminar gastos del usuario
      final gastosAEliminar = gastosBox.values
          .where((g) => g.idUsuario == usuario.username)
          .toList();
      for (var gasto in gastosAEliminar) {
        gasto.delete();
      }

      usuariosBox.deleteAt(index);
      setState(() {});
      if (mounted) {
        _showMessage('Usuario eliminado', isError: false);
      }
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: isError ? AppTheme.errorRed : AppTheme.successGreen,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.cardLight,
      ),
    );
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

  void _verGastosUsuario(Usuario usuario) {
    final gastos = gastosBox.values
        .where((g) => g.idUsuario == usuario.username)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    final total = gastos.fold(0.0, (sum, g) => sum + g.monto);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textMuted,
                borderRadius: AppTheme.radiusFull,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: AppTheme.radiusMd,
                    ),
                    child: Center(
                      child: Text(
                        usuario.nombre[0].toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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
                          'Gastos de ${usuario.nombre}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Total: ${AppConstants.formatMoneda(total)} · ${gastos.length} gastos',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppTheme.textMuted),
            Expanded(
              child: gastos.isEmpty
                  ? Center(
                      child: Text(
                        'Este usuario no tiene gastos',
                        style: GoogleFonts.poppins(
                          color: AppTheme.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: gastos.length,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemBuilder: (ctx, i) {
                        final g = gastos[i];
                        final color =
                            AppConstants.getCategoryColor(g.categoria);
                        final icon =
                            AppConstants.getCategoryIcon(g.categoria);
                        return ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: AppTheme.radiusMd,
                            ),
                            child: Icon(icon, color: color, size: 20),
                          ),
                          title: Text(
                            g.concepto,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${g.categoria} · ${AppConstants.formatFecha(g.fecha)}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          trailing: Text(
                            AppConstants.formatMoneda(g.monto),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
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
                        gradient: AppTheme.accentGradient,
                        borderRadius: AppTheme.radiusMd,
                      ),
                      child: const Icon(Icons.admin_panel_settings_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Panel Admin 🔐',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            widget.usuario.nombre,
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

              // ──── Stats ────
              ValueListenableBuilder(
                valueListenable: usuariosBox.listenable(),
                builder: (context, Box<Usuario> uBox, _) {
                  return ValueListenableBuilder(
                    valueListenable: gastosBox.listenable(),
                    builder: (context, Box<Gasto> gBox, _) {
                      final totalGastos =
                          gBox.values.fold(0.0, (sum, g) => sum + g.monto);
                      final ahora = DateTime.now();
                      final gastosMes = gBox.values
                          .where((g) =>
                              g.fecha.month == ahora.month &&
                              g.fecha.year == ahora.year)
                          .fold(0.0, (sum, g) => sum + g.monto);

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                title: 'Usuarios',
                                value: '${uBox.length}',
                                icon: Icons.people_rounded,
                                color: AppTheme.accentPurple,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                title: 'Total Gastos',
                                value: AppConstants.formatMoneda(totalGastos),
                                icon: Icons.payments_rounded,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                title: 'Este Mes',
                                value: AppConstants.formatMoneda(gastosMes),
                                icon: Icons.trending_up_rounded,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              // ──── Tabs ────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark.withValues(alpha: 0.5),
                  borderRadius: AppTheme.radiusMd,
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: AppTheme.radiusMd,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.black,
                  unselectedLabelColor: AppTheme.textSecondary,
                  labelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Usuarios'),
                    Tab(text: 'Crear Usuario'),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ──── Tab Content ────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // ─── Tab 1: Lista de usuarios ───
                    ValueListenableBuilder(
                      valueListenable: usuariosBox.listenable(),
                      builder: (context, Box<Usuario> box, _) {
                        if (box.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.people_outline_rounded,
                                    size: 48, color: AppTheme.textMuted),
                                const SizedBox(height: 12),
                                Text(
                                  'No hay usuarios',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: box.length,
                          itemBuilder: (context, index) {
                            final usuario = box.getAt(index)!;
                            final gastosCount = gastosBox.values
                                .where(
                                    (g) => g.idUsuario == usuario.username)
                                .length;
                            final gastosTotal = gastosBox.values
                                .where(
                                    (g) => g.idUsuario == usuario.username)
                                .fold(0.0, (sum, g) => sum + g.monto);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.cardDark.withValues(alpha: 0.8),
                                    AppTheme.cardLight.withValues(alpha: 0.5),
                                  ],
                                ),
                                borderRadius: AppTheme.radiusMd,
                                border: Border.all(
                                  color: usuario.esAdmin
                                      ? AppTheme.accentPurple.withValues(alpha: 0.3)
                                      : Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: usuario.esAdmin
                                        ? AppTheme.accentGradient
                                        : AppTheme.primaryGradient,
                                    borderRadius: AppTheme.radiusMd,
                                  ),
                                  child: Center(
                                    child: Text(
                                      usuario.nombre[0].toUpperCase(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: usuario.esAdmin
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      usuario.nombre,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    if (usuario.esAdmin) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentPurple
                                              .withValues(alpha: 0.2),
                                          borderRadius: AppTheme.radiusFull,
                                        ),
                                        child: Text(
                                          'ADMIN',
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.accentPurple,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                subtitle: Text(
                                  '@${usuario.username} · $gastosCount gastos · ${AppConstants.formatMoneda(gastosTotal)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Ver gastos
                                    IconButton(
                                      icon: const Icon(
                                          Icons.receipt_long_rounded,
                                          color: AppTheme.primaryTeal,
                                          size: 20),
                                      onPressed: () =>
                                          _verGastosUsuario(usuario),
                                      tooltip: 'Ver gastos',
                                    ),
                                    // Eliminar (no admin)
                                    if (!usuario.esAdmin)
                                      IconButton(
                                        icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppTheme.errorRed,
                                            size: 20),
                                        onPressed: () => _eliminarUsuario(
                                            index, usuario),
                                        tooltip: 'Eliminar',
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // ─── Tab 2: Crear usuario ───
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: GlassContainer(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.primaryGreen.withValues(alpha: 0.15),
                                    borderRadius: AppTheme.radiusMd,
                                  ),
                                  child: const Icon(
                                    Icons.person_add_rounded,
                                    color: AppTheme.primaryGreen,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Text(
                                  'Nuevo Usuario',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: nombreController,
                              style: GoogleFonts.poppins(
                                  color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Nombre completo',
                                prefixIcon: Icon(Icons.badge_rounded),
                              ),
                              textCapitalization: TextCapitalization.words,
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: userController,
                              style: GoogleFonts.poppins(
                                  color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Nombre de usuario',
                                prefixIcon:
                                    Icon(Icons.alternate_email_rounded),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: passController,
                              obscureText: _obscurePassword,
                              style: GoogleFonts.poppins(
                                  color: AppTheme.textPrimary),
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    color: AppTheme.textSecondary,
                                  ),
                                  onPressed: () => setState(() =>
                                      _obscurePassword = !_obscurePassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            GradientButton(
                              text: 'Crear Usuario',
                              icon: Icons.person_add_rounded,
                              onPressed: crearUsuario,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
