import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_background.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const RegisterScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();
  final _auth = AuthService.instance;

  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _githubCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final success = await _auth.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        githubUser: _githubCtrl.text.trim(),
      );

      if (success) {
        _showSuccess('¡Registro completado con éxito! Por favor inicia sesión.');
        if (mounted) Navigator.pop(context);
      } else {
        _showError('Este correo electrónico ya está registrado.');
      }
    } catch (e) {
      _showError('Error al registrar: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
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
                // Header (Atrás a Login)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        children: [
                          Icon(Icons.arrow_back_ios, color: primaryColor, size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'VOLVER AL LOGIN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white70,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                          child: const Icon(Icons.code_rounded, color: Colors.white, size: 14),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'De-Jobbing',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Hero Image con Marco Tecnológico Fading e Integrado
                Center(
                  child: SizedBox(
                    width: size.width * 0.65,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Halo tecnológico detrás del laptop
                        Container(
                          width: size.width * 0.55,
                          height: 150,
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
                            width: size.width * 0.6,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Corner overlays para el estilo tecnológico sin marco de card
                        Positioned(
                          left: 10,
                          top: 10,
                          child: _techCorner(top: true, left: true, color: primaryColor),
                        ),
                        Positioned(
                          right: 10,
                          top: 10,
                          child: _techCorner(top: true, left: false, color: primaryColor),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: _techCorner(top: false, left: true, color: primaryColor),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: _techCorner(top: false, left: false, color: primaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Título de Registro
                const Text(
                  'REGISTRO',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Únete al ecosistema de microservicios y arquitectura limpia',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Formulario de Registro
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Nombre Completo
                      GlassContainer(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextFormField(
                          controller: _nameCtrl,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa tu nombre' : null,
                          decoration: InputDecoration(
                            icon: Icon(Icons.person_outline, color: primaryColor.withOpacity(0.7)),
                            labelText: 'Nombre Completo',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Correo Electrónico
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
                      const SizedBox(height: 14),

                      // Usuario de GitHub
                      GlassContainer(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextFormField(
                          controller: _githubCtrl,
                          decoration: InputDecoration(
                            icon: Icon(Icons.terminal_outlined, color: primaryColor.withOpacity(0.7)),
                            labelText: 'Usuario de GitHub (Opcional)',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Contraseña
                      GlassContainer(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
                            if (v.length < 6) return 'Debe tener al menos 6 caracteres';
                            return null;
                          },
                          decoration: InputDecoration(
                            icon: Icon(Icons.lock_outline, color: primaryColor.withOpacity(0.7)),
                            labelText: 'Contraseña',
                            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Botón Registrarse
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
                          onPressed: _loading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'REGISTRARSE',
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
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(color: color.withOpacity(0.65), width: 1.5) : BorderSide.none,
          bottom: !top ? BorderSide(color: color.withOpacity(0.65), width: 1.5) : BorderSide.none,
          left: left ? BorderSide(color: color.withOpacity(0.65), width: 1.5) : BorderSide.none,
          right: !left ? BorderSide(color: color.withOpacity(0.65), width: 1.5) : BorderSide.none,
        ),
      ),
    );
  }
}
