import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_background.dart';
import 'register_screen.dart';
import 'root_shell.dart';
import '../theme/route_transitions.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const LoginScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'neomodeon.design@gmail.com');
  final _passwordCtrl = TextEditingController(text: 'password');
  final _auth = AuthService.instance;

  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      // Simular un pequeño retardo tecnológico
      await Future.delayed(const Duration(milliseconds: 800));
      final session = await _auth.login(_emailCtrl.text, _passwordCtrl.text);
      if (session != null) {
        _navigateToHome();
      } else {
        _showError('Credenciales incorrectas o usuario no registrado.');
      }
    } catch (e) {
      _showError('Error al iniciar sesión: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      FadeRouteTransition(
        page: RootShell(
          onToggleTheme: widget.onToggleTheme,
          isDark: widget.isDark,
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF10B981);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (Branding & Navigation a Registro)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [primaryColor.withOpacity(0.4), primaryColor],
                            ),
                          ),
                          child: const Icon(Icons.code_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'De-Jobbing',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          SlideLeftRouteTransition(
                            page: RegisterScreen(
                              onToggleTheme: widget.onToggleTheme,
                              isDark: widget.isDark,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            '¿NO TIENES CUENTA? ',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'REGÍSTRATE',
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Hero Image con Marco Tecnológico Difuso
                // Hero Image con Marco Tecnológico Fading e Integrado
                Center(
                  child: SizedBox(
                    width: size.width * 0.9,
                    height: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Halo tecnológico detrás del laptop
                        Container(
                          width: size.width * 0.8,
                          height: 230,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                primaryColor.withOpacity(0.18),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // Imagen integrada con ShaderMask para desvanecer bordes
                        ShaderMask(
                          shaderCallback: (rect) {
                            return const RadialGradient(
                              center: Alignment.center,
                              radius: 0.5,
                              colors: [Colors.black, Colors.transparent],
                              stops: [0.72, 1.0],
                            ).createShader(rect);
                          },
                          blendMode: BlendMode.dstIn,
                          child: Image.asset(
                            'assets/images/login_tech_hero.jpg',
                            width: size.width * 0.85,
                            height: 240,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Corner overlays para el estilo tecnológico sin marco de card
                        Positioned(
                          left: 14,
                          top: 14,
                          child: _techCorner(top: true, left: true, color: primaryColor),
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          child: _techCorner(top: true, left: false, color: primaryColor),
                        ),
                        Positioned(
                          left: 14,
                          bottom: 14,
                          child: _techCorner(top: false, left: true, color: primaryColor),
                        ),
                        Positioned(
                          right: 14,
                          bottom: 14,
                          child: _techCorner(top: false, left: false, color: primaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Títulos de Login
                const Text(
                  'SIGN IN',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Ingresa a la red de soporte e ingeniería inversa',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Formulario de Credenciales Normales
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Input Email
                      GlassContainer(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Ingresa tu correo';
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                              return 'Correo inválido';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            icon: Icon(Icons.email_outlined, color: primaryColor.withOpacity(0.7)),
                            labelText: 'Correo Electrónico',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Input Password
                      GlassContainer(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          validator: (v) => (v == null || v.isEmpty) ? 'Ingresa tu contraseña' : null,
                          decoration: InputDecoration(
                            icon: Icon(Icons.lock_outline, color: primaryColor.withOpacity(0.7)),
                            labelText: 'Contraseña',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Botón Continuar
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: [
                              primaryColor,
                              const Color(0xFF059669),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _loading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'CONTINUAR',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Términos
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                      children: [
                        const TextSpan(text: 'Al registrarte o acceder, aceptas nuestros '),
                        TextSpan(
                          text: 'Términos y Condiciones',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Copyright
                Center(
                  child: Text(
                    'COPYRIGHT © 2026 DE-JOBBING NETWORK.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _techCorner({required bool top, required bool left, required Color color}) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(color: color.withOpacity(0.65), width: 2) : BorderSide.none,
          bottom: !top ? BorderSide(color: color.withOpacity(0.65), width: 2) : BorderSide.none,
          left: left ? BorderSide(color: color.withOpacity(0.65), width: 2) : BorderSide.none,
          right: !left ? BorderSide(color: color.withOpacity(0.65), width: 2) : BorderSide.none,
        ),
      ),
    );
  }
}
