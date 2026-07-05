import '../models/code_block.dart';
import 'database_helper.dart';

/// Operaciones CRUD sobre la tabla `code_blocks`.
class CodeBlockRepository {
  Future<int> create(CodeBlock block) async {
    final db = await DatabaseHelper.instance.database;
    final map = block.toMap()..remove('id');
    return db.insert('code_blocks', map);
  }

  Future<List<CodeBlock>> getAll({String? category, String? search}) async {
    final db = await DatabaseHelper.instance.database;
    final where = <String>[];
    final args = <dynamic>[];
    if (category != null && category != 'Todos') {
      where.add('category = ?');
      args.add(category);
    }
    if (search != null && search.trim().isNotEmpty) {
      where.add('(title LIKE ? OR tech_stack LIKE ? OR github_user LIKE ?)');
      final q = '%${search.trim()}%';
      args..add(q)..add(q)..add(q);
    }
    final rows = await db.query(
      'code_blocks',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
    return rows.map(CodeBlock.fromMap).toList();
  }

  Future<CodeBlock?> getById(int id) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('code_blocks', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return CodeBlock.fromMap(rows.first);
  }

  Future<int> update(CodeBlock block) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'code_blocks',
      block.toMap(),
      where: 'id = ?',
      whereArgs: [block.id],
    );
  }

  Future<int> updateStatus(int id, String status) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'code_blocks',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('code_blocks', where: 'id = ?', whereArgs: [id]);
  }
}
