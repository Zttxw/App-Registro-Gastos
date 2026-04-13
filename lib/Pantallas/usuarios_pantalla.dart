import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Modelo/usuario.dart';
import '../tema/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class UsuariosPantalla extends StatefulWidget {
  const UsuariosPantalla({super.key});

  @override
  State<UsuariosPantalla> createState() => _UsuariosPantallaState();
}

class _UsuariosPantallaState extends State<UsuariosPantalla> {
  late Box<Usuario> usuariosBox;

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    usuariosBox = Hive.box<Usuario>('usuariosBox');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void agregarUsuario() {
    final nombre = _nombreController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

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
      Usuario(nombre: nombre, username: username, password: password),
    );

    _nombreController.clear();
    _usernameController.clear();
    _passwordController.clear();

    setState(() {});
    _showMessage('¡Usuario agregado correctamente!', isError: false);
  }

  Future<void> _eliminarUsuario(int index, Usuario usuario) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text('¿Estás seguro de eliminar a "${usuario.nombre}"?'),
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
      usuariosBox.deleteAt(index);
      setState(() {});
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
                        'Gestión de Usuarios',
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nombreController,
                        style:
                            GoogleFonts.poppins(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.badge_rounded),
                        ),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _usernameController,
                        style:
                            GoogleFonts.poppins(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Nombre de usuario',
                          prefixIcon: Icon(Icons.alternate_email_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style:
                            GoogleFonts.poppins(color: AppTheme.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: AppTheme.textSecondary,
                            ),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      GradientButton(
                        text: 'Agregar Usuario',
                        icon: Icons.person_add_rounded,
                        onPressed: agregarUsuario,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ──── Título ────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'Usuarios registrados',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // ──── Lista ────
              Expanded(
                child: ValueListenableBuilder(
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
                              'No hay usuarios registrados',
                              style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: box.length,
                      itemBuilder: (context, index) {
                        final usuario = box.getAt(index)!;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.cardDark.withValues(alpha: 0.8),
                                AppTheme.cardLight.withValues(alpha: 0.5),
                              ],
                            ),
                            borderRadius: AppTheme.radiusMd,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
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
                            title: Text(
                              usuario.nombre,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '@${usuario.username}',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            trailing: usuario.esAdmin
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentPurple
                                          .withValues(alpha: 0.2),
                                      borderRadius: AppTheme.radiusFull,
                                    ),
                                    child: Text(
                                      'ADMIN',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.accentPurple,
                                      ),
                                    ),
                                  )
                                : IconButton(
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppTheme.errorRed),
                                    onPressed: () =>
                                        _eliminarUsuario(index, usuario),
                                  ),
                            onTap: () => Navigator.pop(context, usuario),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
