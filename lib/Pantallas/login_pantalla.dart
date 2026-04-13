import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Modelo/usuario.dart';
import '../tema/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';
import 'gastos_pantalla.dart';
import 'AdminPantalla.dart';
import 'registro_pantalla.dart';

class LoginPantalla extends StatefulWidget {
  const LoginPantalla({super.key});

  @override
  State<LoginPantalla> createState() => _LoginPantallaState();
}

class _LoginPantallaState extends State<LoginPantalla>
    with SingleTickerProviderStateMixin {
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
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  void login() {
    if (userController.text.trim().isEmpty ||
        passController.text.trim().isEmpty) {
      _showError("Por favor completa todos los campos");
      return;
    }

    setState(() => _isLoading = true);

    final box = Hive.box<Usuario>('usuariosBox');

    try {
      final usuario = box.values.firstWhere(
        (u) =>
            u.username == userController.text.trim() &&
            u.password == passController.text.trim(),
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() => _isLoading = false);

        if (usuario.esAdmin) {
          Navigator.pushReplacement(
            context,
            _createRoute(AdminPantalla(usuario: usuario)),
          );
        } else {
          Navigator.pushReplacement(
            context,
            _createRoute(
                GastosPantalla(usuarioActual: usuario.username)),
          );
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Usuario o contraseña incorrectos");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.errorRed),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.cardLight,
      ),
    );
  }

  Route _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            )),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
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
                      // ──── Logo ────
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: AppTheme.radiusXl,
                          boxShadow: AppTheme.glowShadow,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.black,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ──── Título ────
                      Text(
                        'GastosPro',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          foreground: Paint()
                            ..shader = AppTheme.primaryGradient.createShader(
                              const Rect.fromLTWH(0, 0, 200, 50),
                            ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Control total de tus finanzas',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ──── Formulario ────
                      GlassContainer(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              'Iniciar Sesión',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Usuario
                            TextField(
                              controller: userController,
                              style: GoogleFonts.poppins(
                                  color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Usuario',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Contraseña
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
                              onSubmitted: (_) => login(),
                            ),
                            const SizedBox(height: 28),

                            // Botón Login
                            GradientButton(
                              text: 'Ingresar',
                              icon: Icons.login_rounded,
                              isLoading: _isLoading,
                              onPressed: login,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ──── Enlace a Registro ────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '¿No tienes cuenta? ',
                            style: GoogleFonts.poppins(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                _createRoute(const RegistroPantalla()),
                              );
                            },
                            child: Text(
                              'Regístrate',
                              style: GoogleFonts.poppins(
                                color: AppTheme.primaryGreen,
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
