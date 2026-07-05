import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

/// Perfil del desarrollador + ajustes (toggle de tema).
class ProfileScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const ProfileScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final session = AuthService.instance.currentSession;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.emerald,
            backgroundImage: session?.avatarUrl != null
                ? NetworkImage(session!.avatarUrl!)
                : null,
            child: session?.avatarUrl == null
                ? const Icon(Icons.person, size: 44, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            session?.name ?? 'Gabriel Martínez',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
          ),
        ),
        Center(
          child: Text(
            session?.githubUser != null && session!.githubUser!.isNotEmpty
                ? 'GitHub: @${session.githubUser} · De-Jobbing'
                : 'Desarrollador · De-Jobbing',
          ),
        ),
        const SizedBox(height: 24),
        GlassContainer(
          child: Column(
            children: [
              _row(
                context,
                icon: isDark ? Icons.dark_mode : Icons.light_mode,
                title: 'Tema ${isDark ? "oscuro" : "claro"}',
                trailing: Switch(
                  value: isDark,
                  onChanged: (_) => onToggleTheme(),
                  activeThumbColor: AppColors.emerald,
                ),
              ),
              const Divider(height: 24),
              _row(context,
                  icon: Icons.info_outline,
                  title: 'Acerca de',
                  subtitle: 'CRUD + API (GitHub · Stripe Sandbox simulado)'),
              const Divider(height: 24),
              _row(context,
                  icon: Icons.storage_outlined,
                  title: 'Datos',
                  subtitle: 'SQLite local persistente'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        GlassContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Sobre el proyecto',
                  style:
                      TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              SizedBox(height: 8),
              Text(
                'Sistema Inverso de Reclutamiento (De-Jobbing): los '
                'desarrolladores publican bloques de código y las empresas '
                'los compran con horas de soporte. Autoría verificada vía '
                'GitHub REST API y pagos en garantía (escrow) simulados.',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        GlassContainer(
          radius: 26,
          padding: EdgeInsets.zero,
          onTap: () {
            AuthService.instance.logout();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => LoginScreen(
                  onToggleTheme: onToggleTheme,
                  isDark: isDark,
                ),
              ),
              (route) => false,
            );
          },
          child: Container(
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.redAccent.withOpacity(0.35), width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.logout, color: Colors.redAccent, size: 20),
                SizedBox(width: 8),
                Text(
                  'Cerrar Sesión',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              if (subtitle != null)
                Text(subtitle, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }
}
