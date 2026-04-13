import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Modelo/usuario.dart';
import '../tema/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class RegistroPantalla extends StatefulWidget {
  const RegistroPantalla({super.key});

  @override
  State<RegistroPantalla> createState() => _RegistroPantallaState();
}

class _RegistroPantallaState extends State<RegistroPantalla>
    with SingleTickerProviderStateMixin {
  final nombreController = TextEditingController();
  final userController = TextEditingController();
  final passController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    nombreController.dispose();
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  void registrar() {
    final nombre = nombreController.text.trim();
    final username = userController.text.trim();
    final password = passController.text.trim();

    if (nombre.isEmpty || username.isEmpty || password.isEmpty) {
      _showMessage("Completa todos los campos", isError: true);
      return;
    }

    if (password.length < 4) {
      _showMessage("La contraseña debe tener al menos 4 caracteres",
          isError: true);
      return;
    }

    final box = Hive.box<Usuario>('usuariosBox');
    final existe = box.values.any((u) => u.username == username);

    if (existe) {
      _showMessage("Ese nombre de usuario ya existe", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final usuario = Usuario(
      nombre: nombre,
      username: username,
      password: password,
    );

    box.add(usuario);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage("¡Cuenta creada exitosamente!", isError: false);
      Navigator.pop(context);
    });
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ──── Ícono ────
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: AppTheme.radiusXl,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentPurple.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_add_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Crear Cuenta',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Llena tus datos para comenzar',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // ──── Formulario ────
                      GlassContainer(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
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
                            const SizedBox(height: 16),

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
                            const SizedBox(height: 16),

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
                                  onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            GradientButton(
                              text: 'Registrarse',
                              icon: Icons.how_to_reg_rounded,
                              isLoading: _isLoading,
                              gradient: AppTheme.accentGradient,
                              onPressed: registrar,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ──── Volver a Login ────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '¿Ya tienes cuenta? ',
                            style: GoogleFonts.poppins(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              'Inicia Sesión',
                              style: GoogleFonts.poppins(
                                color: AppTheme.accentPurple,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
