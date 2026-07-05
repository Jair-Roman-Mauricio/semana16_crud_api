import 'package:flutter/material.dart';
import '../widgets/gradient_background.dart';
import '../widgets/glass_bottom_nav.dart';
import 'home_screen.dart';
import 'market_screen.dart';
import 'transactions_screen.dart';
import 'profile_screen.dart';

/// Contenedor principal con la barra de navegación de vidrio (Diseño 3).
class RootShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const RootShell({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  // Clave para forzar recarga de datos al volver a una pestaña.
  Key _dataKey = UniqueKey();

  void _refresh() => setState(() => _dataKey = UniqueKey());

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        key: _dataKey,
        onToggleTheme: widget.onToggleTheme,
        isDark: widget.isDark,
        onGoToMarket: () => setState(() => _index = 1),
        onChanged: _refresh,
      ),
      MarketScreen(key: _dataKey, onChanged: _refresh),
      TransactionsScreen(key: _dataKey, onChanged: _refresh),
      ProfileScreen(
        onToggleTheme: widget.onToggleTheme,
        isDark: widget.isDark,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: GradientBackground(
        child: SafeArea(bottom: false, child: pages[_index]),
      ),
      bottomNavigationBar: GlassBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() {
          _index = i;
          _dataKey = UniqueKey(); // recarga datos al cambiar de pestaña
        }),
      ),
    );
  }
}
