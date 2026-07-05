import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/code_block_repository.dart';
import '../data/transaction_repository.dart';
import '../models/code_block.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circle_action_button.dart';
import '../widgets/code_block_card.dart';
import '../widgets/glass_container.dart';
import 'code_block_detail_screen.dart';
import 'code_block_form_screen.dart';
import '../theme/route_transitions.dart';

/// Pantalla Inicio — replica el layout del Diseño 3 adaptado a De-Jobbing.
class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;
  final VoidCallback onGoToMarket;
  final VoidCallback onChanged;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
    required this.onGoToMarket,
    required this.onChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = CodeBlockRepository();
  final _txRepo = TransactionRepository();
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final blocks = await _repo.getAll();
    final escrow = await _txRepo.totalInEscrow();
    return _HomeData(blocks: blocks, escrow: escrow);
  }

  void _reload() {
    final newFuture = _load();
    setState(() {
      _future = newFuture;
    });
    widget.onChanged();
  }

  Future<void> _openCreate() async {
    final created = await Navigator.push<bool>(
      context,
      SlideUpRouteTransition(page: const CodeBlockFormScreen()),
    );
    if (created == true) _reload();
  }

  Future<void> _openDetail(CodeBlock block) async {
    final changed = await Navigator.push<bool>(
      context,
      SlideUpRouteTransition(
        page: CodeBlockDetailScreen(blockId: block.id!),
      ),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              _header(context),
              const SizedBox(height: 24),
              _balanceCard(context, data?.escrow ?? 0),
              const SizedBox(height: 24),
              _actions(context),
              const SizedBox(height: 24),
              _banner(context),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text('Explora el Marketplace de Código',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: widget.onGoToMarket,
                    child: Text('Ver todo',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(
                    child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator()))
              else
                _horizontalCatalog(context, data?.blocks ?? []),
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    final session = AuthService.instance.currentSession;
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.emerald,
          backgroundImage: session?.avatarUrl != null
              ? NetworkImage(session!.avatarUrl!)
              : null,
          child: session?.avatarUrl == null
              ? const Icon(Icons.code, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hola, Dev 👋',
                  style: Theme.of(context).textTheme.bodySmall),
              Text(
                session?.name ?? 'Gabriel Martínez',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
        ),
        _iconBtn(
          icon: widget.isDark ? Icons.light_mode : Icons.dark_mode,
          onTap: widget.onToggleTheme,
        ),
        const SizedBox(width: 8),
        _iconBtn(icon: Icons.notifications_none_rounded, onTap: () {}),
      ],
    );
  }

  Widget _iconBtn({required IconData icon, required VoidCallback onTap}) {
    return GlassContainer(
      radius: 16,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 22)),
    );
  }

  Widget _balanceCard(BuildContext context, double escrow) {
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    return GlassContainer(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Total en Garantía (Escrow)',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(width: 6),
              const Icon(Icons.lock_outline, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    currency.format(escrow),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 34),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary),
                    Text('+16.18%',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CircleActionButton(
            icon: Icons.add_box_outlined,
            label: 'Publicar',
            onTap: _openCreate),
        CircleActionButton(
            icon: Icons.verified_outlined,
            label: 'Verificar',
            onTap: widget.onGoToMarket),
        CircleActionButton(
            icon: Icons.shopping_bag_outlined,
            label: 'Comprar',
            onTap: widget.onGoToMarket),
        CircleActionButton(
            icon: Icons.grid_view_rounded,
            label: 'Más',
            onTap: widget.onGoToMarket),
      ],
    );
  }

  Widget _banner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0E3B2A), Color(0xFF10B981)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('EL FUTURO DEL',
                    style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        letterSpacing: 1.2)),
                const Text('TALENTO — De-Jobbing',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _openCreate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('PUBLICAR AHORA',
                        style: TextStyle(
                            color: Color(0xFF0E3B2A),
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.emerald.withOpacity(0.3),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/tech_core.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _horizontalCatalog(BuildContext context, List<CodeBlock> blocks) {
    if (blocks.isEmpty) {
      return GlassContainer(
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 40),
            const SizedBox(height: 8),
            const Text('Aún no hay bloques publicados.'),
            const SizedBox(height: 4),
            TextButton(
                onPressed: _openCreate,
                child: const Text('Publica el primero')),
          ],
        ),
      );
    }
    return SizedBox(
      height: 250,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: blocks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) => SizedBox(
          width: 175,
          child: CodeBlockCard(
            block: blocks[i],
            wide: false,
            onTap: () => _openDetail(blocks[i]),
          ),
        ),
      ),
    );
  }
}

class _HomeData {
  final List<CodeBlock> blocks;
  final double escrow;
  _HomeData({required this.blocks, required this.escrow});
}
