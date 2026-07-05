import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/code_block_repository.dart';
import '../data/transaction_repository.dart';
import '../models/app_transaction.dart';
import '../models/code_block.dart';
import '../services/payment_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_background.dart';

/// Pasarela de pago SIMULADA (estilo Stripe Sandbox) → crea el escrow.
class PaymentScreen extends StatefulWidget {
  final CodeBlock block;
  const PaymentScreen({super.key, required this.block});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _payment = PaymentService();
  final _txRepo = TransactionRepository();
  final _blockRepo = CodeBlockRepository();

  final _company = TextEditingController(text: 'TechCorp S.A.');
  final _number = TextEditingController(text: '4242 4242 4242 4242');
  final _holder = TextEditingController();
  final _expiry = TextEditingController(text: '12/28');
  final _cvv = TextEditingController(text: '123');

  bool _processing = false;
  bool _includeSupport = false; // para soporte opcional

  final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

  /// Monto a cobrar: incluye el soporte si es obligatorio o si el comprador lo eligió.
  double get _amount =>
      widget.block.totalWith(widget.block.supportRequired || _includeSupport);

  @override
  void dispose() {
    for (final c in [_company, _number, _holder, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _processing = true);

    final result = await _payment.processEscrow(
      cardNumber: _number.text,
      cardHolder: _holder.text,
      expiry: _expiry.text,
      cvv: _cvv.text,
      amount: _amount,
    );

    if (!mounted) return;

    if (!result.ok) {
      setState(() => _processing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Pago rechazado.')),
      );
      return;
    }

    // Registra la transacción en garantía y marca el bloque como vendido.
    await _txRepo.create(AppTransaction(
      codeBlockId: widget.block.id!,
      codeBlockTitle: widget.block.title,
      buyerCompany: _company.text.trim(),
      amount: _amount,
      status: 'en_garantia',
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _blockRepo.updateStatus(widget.block.id!, 'vendido');

    if (!mounted) return;
    await _showSuccess(result.chargeId!);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _showSuccess(String chargeId) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Pago en garantía'),
          ],
        ),
        content: Text(
          'El pago de ${_currency.format(_amount)} '
          '${(widget.block.supportRequired || _includeSupport) && widget.block.hasSupport ? "(proyecto + soporte) " : ""}'
          'quedó retenido en garantía (escrow).\n\n'
          'Cargo simulado: $chargeId\n\nYa puedes ver el repositorio del '
          'proyecto. El dinero se libera al desarrollador cuando confirmes '
          'la entrega.',
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Pago seguro (Escrow)')),
      body: GradientBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                _summary(),
                const SizedBox(height: 20),
                const Text('Datos de pago (modo prueba)',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 12),
                _field(_company, 'Empresa compradora'),
                _field(_number, 'Número de tarjeta',
                    keyboard: TextInputType.number),
                _field(_holder, 'Titular de la tarjeta'),
                Row(
                  children: [
                    Expanded(child: _field(_expiry, 'MM/AA')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field(_cvv, 'CVV',
                            keyboard: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Icon(Icons.lock, size: 14),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pago simulado con Stripe Sandbox. No se cobra dinero real.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _processing ? null : _pay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    child: _processing
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Pagar ${_currency.format(_amount)}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary() {
    final b = widget.block;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(b.title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 2),
          Text('@${b.githubUser}', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 12),
          _summaryRow('Precio del proyecto', b.price),
          // Soporte obligatorio: siempre incluido en el total.
          if (b.hasSupport && b.supportRequired) ...[
            const SizedBox(height: 6),
            _summaryRow(
              'Soporte · ${b.supportHours}h × '
              '${_currency.format(CodeBlock.supportHourlyRate)}/h (obligatorio)',
              b.supportCost,
            ),
          ],
          // Soporte opcional: el comprador decide si lo incluye.
          if (b.hasSupport && !b.supportRequired) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: _includeSupport,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (v) =>
                    setState(() => _includeSupport = v ?? false),
                title: Text(
                  'Añadir soporte · ${b.supportHours}h '
                  '(+${_currency.format(b.supportCost)})',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              Text(_currency.format(_amount),
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: Theme.of(context).colorScheme.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          const SizedBox(width: 8),
          Text(_currency.format(value),
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _field(TextEditingController c, String label,
      {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassContainer(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextFormField(
          controller: c,
          keyboardType: keyboard,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Requerido' : null,
          decoration:
              InputDecoration(labelText: label, border: InputBorder.none),
        ),
      ),
    );
  }
}
