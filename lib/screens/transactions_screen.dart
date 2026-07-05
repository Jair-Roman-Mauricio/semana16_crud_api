import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/transaction_repository.dart';
import '../models/app_transaction.dart';
import '../widgets/glass_container.dart';

/// Lista de transacciones/escrows con opción de liberar el pago.
class TransactionsScreen extends StatefulWidget {
  final VoidCallback onChanged;
  const TransactionsScreen({super.key, required this.onChanged});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _repo = TransactionRepository();
  late Future<List<AppTransaction>> _future;
  final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _future = _repo.getAll();
  }

  void _reload() {
    final future = _repo.getAll();
    setState(() {
      _future = future;
    });
    widget.onChanged();
  }

  Future<void> _release(AppTransaction tx) async {
    await _repo.updateStatus(tx.id!, 'liberado');
    _reload();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pago liberado al desarrollador.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Text('Transacciones',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
        ),
        Expanded(
          child: FutureBuilder<List<AppTransaction>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final txs = snapshot.data ?? [];
              if (txs.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text(
                        'Aún no hay compras. Compra un bloque en el Mercado.'),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                itemCount: txs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _tile(txs[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tile(AppTransaction tx) {
    final released = tx.status == 'liberado';
    final date = DateTime.tryParse(tx.createdAt);
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tx.codeBlockTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              Text(_currency.format(tx.amount),
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Comprador: ${tx.buyerCompany}',
              style: const TextStyle(fontSize: 13)),
          if (date != null)
            Text(DateFormat('dd MMM yyyy · HH:mm').format(date),
                style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (released ? Colors.green : Colors.orange)
                      .withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(released ? Icons.check_circle : Icons.lock_clock,
                        size: 14,
                        color: released ? Colors.green : Colors.orange),
                    const SizedBox(width: 6),
                    Text(released ? 'Liberado' : 'En garantía',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                released ? Colors.green : Colors.orange)),
                  ],
                ),
              ),
              const Spacer(),
              if (!released)
                FilledButton.tonal(
                  onPressed: () => _release(tx),
                  child: const Text('Liberar pago'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
