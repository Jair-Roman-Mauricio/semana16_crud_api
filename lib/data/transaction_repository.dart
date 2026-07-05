import '../models/app_transaction.dart';
import 'database_helper.dart';

/// Operaciones sobre la tabla `transactions` (escrow simulado).
class TransactionRepository {
  Future<int> create(AppTransaction tx) async {
    final db = await DatabaseHelper.instance.database;
    final map = tx.toMap()..remove('id');
    return db.insert('transactions', map);
  }

  Future<List<AppTransaction>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('transactions', orderBy: 'id DESC');
    return rows.map(AppTransaction.fromMap).toList();
  }

  Future<int> updateStatus(int id, String status) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'transactions',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Suma de los montos en garantía (para el "balance" del Diseño 3).
  Future<double> totalInEscrow() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM transactions "
      "WHERE status = 'en_garantia'",
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<double> totalAll() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db
        .rawQuery("SELECT COALESCE(SUM(amount), 0) AS total FROM transactions");
    return (result.first['total'] as num).toDouble();
  }
}
