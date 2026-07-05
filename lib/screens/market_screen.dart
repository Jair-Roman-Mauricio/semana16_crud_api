import 'package:flutter/material.dart';

import '../data/code_block_repository.dart';
import '../models/code_block.dart';
import '../widgets/category_chips.dart';
import '../widgets/code_block_card.dart';
import '../widgets/glass_container.dart';
import 'code_block_detail_screen.dart';
import 'code_block_form_screen.dart';
import '../theme/route_transitions.dart';

/// Mercado — catálogo completo con buscador y filtros (operación READ).
class MarketScreen extends StatefulWidget {
  final VoidCallback onChanged;
  const MarketScreen({super.key, required this.onChanged});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _repo = CodeBlockRepository();
  final _searchCtrl = TextEditingController();

  String _category = 'Todos';
  String _search = '';
  late Future<List<CodeBlock>> _future;

  static const _filters = ['Todos', ...CodeBlock.categories];

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<List<CodeBlock>> _load() =>
      _repo.getAll(category: _category, search: _search);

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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text('Mercado de Código',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 22)),
              ),
              GlassContainer(
                radius: 16,
                padding: EdgeInsets.zero,
                onTap: _openCreate,
                child: const SizedBox(
                    width: 44, height: 44, child: Icon(Icons.add, size: 24)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Buscador de vidrio.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassContainer(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                _search = v;
                _reload();
              },
              decoration: const InputDecoration(
                icon: Icon(Icons.search),
                hintText: 'Buscar por título, stack o autor…',
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CategoryChips(
            categories: _filters,
            selected: _category,
            onSelected: (c) {
              _category = c;
              _reload();
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: FutureBuilder<List<CodeBlock>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final blocks = snapshot.data ?? [];
              if (blocks.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('No se encontraron bloques.'),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                itemCount: blocks.length,
                separatorBuilder: (context, index) => const SizedBox(height: 14),
                itemBuilder: (context, i) => CodeBlockCard(
                  block: blocks[i],
                  wide: true,
                  onTap: () => _openDetail(blocks[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
