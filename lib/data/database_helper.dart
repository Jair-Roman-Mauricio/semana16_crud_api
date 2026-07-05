import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Singleton que abre/crea la base de datos SQLite y define el esquema.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dejobbing.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: (db, oldV, newV) async {
        await db.execute('DROP TABLE IF EXISTS transactions');
        await db.execute('DROP TABLE IF EXISTS code_blocks');
        await db.execute('DROP TABLE IF EXISTS users');
        await _onCreate(db, newV);
      },
      onOpen: (db) async {
        final tables = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='users'",
        );
        if (tables.isEmpty) {
          await db.execute('''
            CREATE TABLE users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              password TEXT,
              github_user TEXT,
              auth_provider TEXT NOT NULL,
              avatar_url TEXT
            )
          ''');
          await db.insert('users', {
            'name': 'Gabriel Martínez',
            'email': 'neomodeon.design@gmail.com',
            'password': 'password',
            'github_user': 'torvalds',
            'auth_provider': 'local',
            'avatar_url': 'https://avatars.githubusercontent.com/u/1024025?v=4',
          });
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE code_blocks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        tech_stack TEXT NOT NULL,
        price REAL NOT NULL,
        support_hours INTEGER NOT NULL DEFAULT 0,
        support_required INTEGER NOT NULL DEFAULT 0,
        github_user TEXT NOT NULL,
        github_repo TEXT,
        status TEXT NOT NULL DEFAULT 'disponible',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code_block_id INTEGER NOT NULL,
        code_block_title TEXT NOT NULL,
        buyer_company TEXT NOT NULL,
        amount REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'en_garantia',
        created_at TEXT NOT NULL,
        FOREIGN KEY (code_block_id) REFERENCES code_blocks (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT,
        github_user TEXT,
        auth_provider TEXT NOT NULL,
        avatar_url TEXT
      )
    ''');

    await _seed(db);
  }

  /// Datos de ejemplo para que la demo no arranque vacía.
  Future<void> _seed(Database db) async {
    // Seed default user
    await db.insert('users', {
      'name': 'Gabriel Martínez',
      'email': 'neomodeon.design@gmail.com',
      'password': 'password',
      'github_user': 'torvalds',
      'auth_provider': 'local',
      'avatar_url': 'https://avatars.githubusercontent.com/u/1024025?v=4',
    });

    final now = DateTime.now().toIso8601String();
    final samples = [
      {
        // Soporte OBLIGATORIO: el comprador debe pagar el mantenimiento.
        'title': 'App de Delivery (Flutter + Firebase)',
        'description':
            'Aplicación móvil completa de delivery: pedidos en tiempo real, '
                'pagos, notificaciones push y panel de repartidor.',
        'category': 'App Móvil',
        'tech_stack': 'Flutter, Dart, Firebase, Stripe',
        'price': 1200.0,
        'support_hours': 8,
        'support_required': 1,
        'github_user': 'flutter',
        'github_repo': 'flutter',
        'status': 'disponible',
        'created_at': now,
      },
      {
        // Soporte OPCIONAL: el comprador decide si lo paga.
        'title': 'Dashboard E-commerce Analítico',
        'description':
            'Panel administrativo web para e-commerce: métricas de ventas, '
                'gestión de inventario y reportes exportables.',
        'category': 'App Web',
        'tech_stack': 'React, TypeScript, Node.js, PostgreSQL',
        'price': 950.0,
        'support_hours': 5,
        'support_required': 0,
        'github_user': 'facebook',
        'github_repo': 'react',
        'status': 'disponible',
        'created_at': now,
      },
      {
        // SIN soporte ofrecido.
        'title': 'API de Autenticación (JWT + OAuth)',
        'description':
            'Backend de autenticación seguro y escalable: JWT, refresh tokens, '
                'OAuth2, rate-limiting y documentación OpenAPI.',
        'category': 'Backend / API',
        'tech_stack': 'Node.js, Express, PostgreSQL, Docker',
        'price': 1400.0,
        'support_hours': 0,
        'support_required': 0,
        'github_user': 'torvalds',
        'github_repo': 'linux',
        'status': 'disponible',
        'created_at': now,
      },
    ];
    for (final s in samples) {
      await db.insert('code_blocks', s);
    }
  }
}
