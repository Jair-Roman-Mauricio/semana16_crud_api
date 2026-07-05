import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/code_block_repository.dart';
import '../models/code_block.dart';
import '../models/github_profile.dart';
import '../services/github_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_background.dart';
import '../widgets/github_profile_card.dart';
import 'code_block_form_screen.dart';
import 'payment_screen.dart';

/// Detalle de un bloque (READ) + perfil GitHub + Comprar (escrow) + Editar/Borrar.
class CodeBlockDetailScreen extends StatefulWidget {
  final int blockId;
  const CodeBlockDetailScreen({super.key, required this.blockId});

  @override
  State<CodeBlockDetailScreen> createState() => _CodeBlockDetailScreenState();
}

class _CodeBlockDetailScreenState extends State<CodeBlockDetailScreen> {
  final _repo = CodeBlockRepository();
  final _github = GithubService();

  CodeBlock? _block;
  GithubProfile? _profile;
  bool _loading = true;
  bool _dirty = false; // si hubo cambios, avisar a la pantalla anterior

  final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final block = await _repo.getById(widget.blockId);
    setState(() {
      _block = block;
      _loading = false;
    });
    // Verificación GitHub en segundo plano (no bloquea la UI).
    if (block != null) {
      try {
        final profile = await _github.fetchProfile(block.githubUser);
        if (mounted) setState(() => _profile = profile);
      } catch (_) {/* silencioso en el detalle */}
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CodeBlockFormScreen(existing: _block),
      ),
    );
    if (saved == true) {
      _dirty = true;
      _load();
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar bloque'),
        content: const Text('¿Seguro que quieres retirar este listado?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirm == true && _block?.id != null) {
      await _repo.delete(_block!.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _buy() async {
    final purchased = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(block: _block!)),
    );
    if (purchased == true) {
      _dirty = true;
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {},
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _dirty),
          ),
          actions: [
            if (_block != null) ...[
              IconButton(
                  onPressed: _edit, icon: const Icon(Icons.edit_outlined)),
              IconButton(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline)),
            ],
          ],
        ),
        body: GradientBackground(
          child: SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _block == null
                    ? const Center(child: Text('Bloque no encontrado.'))
                    : _content(),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final b = _block!;
    final sold = b.status == 'vendido';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        Text(b.title,
            style:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _tag(b.category),
            if (b.hasSupport)
              _tag('${b.supportHours}h soporte'
                  '${b.supportRequired ? " · obligatorio" : ""}'),
            _tag(sold ? 'VENDIDO' : 'Disponible'),
          ],
        ),
        const SizedBox(height: 16),
        GlassContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Desglose: precio del proyecto + soporte (obligatorio/opcional).
              _priceRow('Precio del proyecto', b.price),
              if (b.hasSupport) ...[
                const SizedBox(height: 6),
                _priceRow(
                  'Soporte · ${b.supportHours}h × '
                  '${_currency.format(CodeBlock.supportHourlyRate)}/h '
                  '${b.supportRequired ? "(obligatorio)" : "(opcional)"}',
                  b.supportCost,
                ),
              ],
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    b.hasSupport && !b.supportRequired
                        ? 'Total (sin soporte)'
                        : 'Total a pagar',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(_currency.format(b.baseTotal),
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                          color: Theme.of(context).colorScheme.primary)),
                ],
              ),
              if (b.hasSupport && !b.supportRequired) ...[
                const SizedBox(height: 6),
                Text(
                  'Podrás añadir el soporte (+${_currency.format(b.supportCost)}) '
                  'al momento de pagar.',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              Text(b.description),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.layers_outlined, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(b.techStack)),
                ],
              ),
              const SizedBox(height: 12),
              _repoAccess(b, sold),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Autoría verificada (GitHub)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        if (_profile == null)
          GlassContainer(
            child: Row(
              children: [
                const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('Verificando @${b.githubUser} en GitHub…')),
              ],
            ),
          )
        else
          GithubProfileCard(profile: _profile!),
        const SizedBox(height: 24),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: sold ? null : _buy,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
            ),
            icon: Icon(sold ? Icons.check : Icons.lock_outline),
            label: Text(
              sold
                  ? 'Vendido'
                  : 'Comprar desde ${_currency.format(b.baseTotal)} (escrow)',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _priceRow(String label, double value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          const SizedBox(width: 8),
          Text(_currency.format(value),
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      );

  /// El repositorio solo se revela al completar la compra del proyecto.
  Widget _repoAccess(CodeBlock b, bool sold) {
    final primary = Theme.of(context).colorScheme.primary;
    if (sold) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_open_rounded, size: 18, color: primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Repositorio desbloqueado',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  SelectableText(
                    'github.com/${b.githubUser}/${b.githubRepo}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: const [
          Icon(Icons.lock_outline, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'El repositorio se revela al completar la compra del proyecto.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary)),
      );
}
