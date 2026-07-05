/// Pasarela de pago SIMULADA (estilo Stripe Sandbox). No mueve dinero real:
/// valida una tarjeta ficticia y simula la latencia de la pasarela.
class PaymentService {
  /// Simula el cobro y la retención en garantía (escrow).
  /// Devuelve un id de "cargo" ficticio si tiene éxito.
  Future<PaymentResult> processEscrow({
    required String cardNumber,
    required String cardHolder,
    required String expiry,
    required String cvv,
    required double amount,
  }) async {
    // Simula el ida y vuelta con la pasarela.
    await Future.delayed(const Duration(milliseconds: 1600));

    final digits = cardNumber.replaceAll(RegExp(r'\s+'), '');
    if (digits.length < 15 || digits.length > 16) {
      return PaymentResult.failure('Número de tarjeta inválido.');
    }
    if (cardHolder.trim().isEmpty) {
      return PaymentResult.failure('Ingresa el nombre del titular.');
    }
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry.trim())) {
      return PaymentResult.failure('Fecha de expiración inválida (MM/AA).');
    }
    if (cvv.trim().length < 3) {
      return PaymentResult.failure('CVV inválido.');
    }

    final chargeId =
        'ch_test_${DateTime.now().millisecondsSinceEpoch.toRadixString(16)}';
    return PaymentResult.success(chargeId);
  }
}

class PaymentResult {
  final bool ok;
  final String? chargeId;
  final String? error;

  PaymentResult._(this.ok, this.chargeId, this.error);
  factory PaymentResult.success(String chargeId) =>
      PaymentResult._(true, chargeId, null);
  factory PaymentResult.failure(String error) =>
      PaymentResult._(false, null, error);
}
