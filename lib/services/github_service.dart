import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/github_profile.dart';

/// Consume la GitHub REST API pública (sin token, 60 req/h) para verificar
/// la autoría / reputación de un desarrollador.
class GithubService {
  static const _base = 'https://api.github.com';

  /// Devuelve el perfil o `null` si el usuario no existe (404).
  /// Lanza [GithubException] ante otros errores (rate limit, red).
  Future<GithubProfile?> fetchProfile(String username) async {
    final user = username.trim();
    if (user.isEmpty) return null;

    final headers = {'Accept': 'application/vnd.github+json'};

    final userRes =
        await http.get(Uri.parse('$_base/users/$user'), headers: headers);

    if (userRes.statusCode == 404) return null;
    if (userRes.statusCode == 403) {
      throw GithubException(
          'Límite de la API de GitHub alcanzado. Intenta en unos minutos.');
    }
    if (userRes.statusCode != 200) {
      throw GithubException('Error de GitHub (${userRes.statusCode}).');
    }

    final userJson = jsonDecode(userRes.body) as Map<String, dynamic>;

    // Top repos por estrellas (para calcular reputación).
    List<dynamic> repos = [];
    final repoRes = await http.get(
      Uri.parse('$_base/users/$user/repos?sort=stars&per_page=5'),
      headers: headers,
    );
    if (repoRes.statusCode == 200) {
      repos = jsonDecode(repoRes.body) as List<dynamic>;
      repos.sort((a, b) => ((b['stargazers_count'] as int?) ?? 0)
          .compareTo((a['stargazers_count'] as int?) ?? 0));
    }

    return GithubProfile.fromJson(userJson, repos);
  }

  /// Verifica que un repositorio exista y devuelve sus datos.
  /// Devuelve `null` si el repo (o el usuario) no existe (404).
  Future<GithubRepo?> fetchRepo(String owner, String repo) async {
    final o = owner.trim();
    final r = repo.trim();
    if (o.isEmpty || r.isEmpty) return null;

    final res = await http.get(
      Uri.parse('$_base/repos/$o/$r'),
      headers: {'Accept': 'application/vnd.github+json'},
    );

    if (res.statusCode == 404) return null;
    if (res.statusCode == 403) {
      throw GithubException(
          'Límite de la API de GitHub alcanzado. Intenta en unos minutos.');
    }
    if (res.statusCode != 200) {
      throw GithubException('Error de GitHub (${res.statusCode}).');
    }

    return GithubRepo.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

class GithubException implements Exception {
  final String message;
  GithubException(this.message);
  @override
  String toString() => message;
}
