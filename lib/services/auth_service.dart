import '../data/database_helper.dart';

/// Modelo que representa la sesión del usuario autenticado.
class UserSession {
  final int id;
  final String name;
  final String email;
  final String? githubUser;
  final String authProvider; // 'local' o 'google'
  final String? avatarUrl;

  UserSession({
    required this.id,
    required this.name,
    required this.email,
    this.githubUser,
    required this.authProvider,
    this.avatarUrl,
  });

  factory UserSession.fromMap(Map<String, dynamic> map) {
    return UserSession(
      id: map['id'] as int,
      name: map['name'] as String,
      email: map['email'] as String,
      githubUser: map['github_user'] as String?,
      authProvider: map['auth_provider'] as String,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'github_user': githubUser,
      'auth_provider': authProvider,
      'avatar_url': avatarUrl,
    };
  }
}

/// Servicio de autenticación que interactúa con la base de datos SQLite.
class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  // Almacena la sesión activa del usuario en memoria para la app.
  UserSession? _currentSession;
  UserSession? get currentSession => _currentSession;

  bool get isAuthenticated => _currentSession != null;

  /// Inicia sesión con credenciales tradicionales.
  Future<UserSession?> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'users',
      where: 'email = ? AND password = ? AND auth_provider = ?',
      whereArgs: [email.trim().toLowerCase(), password, 'local'],
      limit: 1,
    );

    if (results.isEmpty) return null;

    _currentSession = UserSession.fromMap(results.first);
    return _currentSession;
  }

  /// Registra un nuevo usuario en el sistema.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String githubUser,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // Validar si el email ya existe
      final exists = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.trim().toLowerCase()],
      );
      if (exists.isNotEmpty) return false;

      // Obtener avatar por defecto o de GitHub
      final avatarUrl = githubUser.trim().isNotEmpty
          ? 'https://avatars.githubusercontent.com/${githubUser.trim()}'
          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=10B981&color=fff';

      await db.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'github_user': githubUser.trim(),
        'auth_provider': 'local',
        'avatar_url': avatarUrl,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Inicia sesión simulada o registra a través de Google.
  Future<UserSession> loginWithGoogle({
    required String name,
    required String email,
    required String avatarUrl,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (results.isNotEmpty) {
      // Usuario existente, actualizamos sus datos de Google si es necesario
      final userMap = Map<String, dynamic>.from(results.first);
      await db.update(
        'users',
        {
          'name': name.trim(),
          'avatar_url': avatarUrl,
          'auth_provider': 'google',
        },
        where: 'id = ?',
        whereArgs: [userMap['id']],
      );
      userMap['name'] = name.trim();
      userMap['avatar_url'] = avatarUrl;
      userMap['auth_provider'] = 'google';
      _currentSession = UserSession.fromMap(userMap);
    } else {
      // Nuevo usuario por Google
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': '', // Sin contraseña para cuentas federadas
        'github_user': 'google-user', // Mock GitHub user
        'auth_provider': 'google',
        'avatar_url': avatarUrl,
      });
      _currentSession = UserSession(
        id: id,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        githubUser: 'google-user',
        authProvider: 'google',
        avatarUrl: avatarUrl,
      );
    }

    return _currentSession!;
  }

  /// Cierra la sesión activa.
  void logout() {
    _currentSession = null;
  }
}
