/// Transacción / depósito en garantía (escrow) simulado sobre un bloque de código.
class AppTransaction {
  final int? id;
  final int codeBlockId;
  final String codeBlockTitle; // desnormalizado para mostrar fácil en la lista
  final String buyerCompany;
  final double amount;
  final String status; // en_garantia | liberado
  final String createdAt;

  AppTransaction({
    this.id,
    required this.codeBlockId,
    required this.codeBlockTitle,
    required this.buyerCompany,
    required this.amount,
    this.status = 'en_garantia',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'code_block_id': codeBlockId,
        'code_block_title': codeBlockTitle,
        'buyer_company': buyerCompany,
        'amount': amount,
        'status': status,
        'created_at': createdAt,
      };

  factory AppTransaction.fromMap(Map<String, dynamic> map) => AppTransaction(
        id: map['id'] as int?,
        codeBlockId: map['code_block_id'] as int,
        codeBlockTitle: map['code_block_title'] as String,
        buyerCompany: map['buyer_company'] as String,
        amount: (map['amount'] as num).toDouble(),
        status: map['status'] as String,
        createdAt: map['created_at'] as String,
      );
}
