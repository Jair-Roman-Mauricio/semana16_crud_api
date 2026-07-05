/// Perfil de GitHub obtenido de la GitHub REST API (verificación de autoría).
class GithubProfile {
  final String login;
  final String? name;
  final String avatarUrl;
  final String? bio;
  final int publicRepos;
  final int followers;
  final int totalStars; // suma de estrellas de los repos top
  final List<GithubRepo> topRepos;

  GithubProfile({
    required this.login,
    this.name,
    required this.avatarUrl,
    this.bio,
    required this.publicRepos,
    required this.followers,
    required this.totalStars,
    required this.topRepos,
  });

  factory GithubProfile.fromJson(
    Map<String, dynamic> user,
    List<dynamic> repos,
  ) {
    final parsedRepos = repos
        .map((r) => GithubRepo.fromJson(r as Map<String, dynamic>))
        .toList();
    final stars =
        parsedRepos.fold<int>(0, (sum, r) => sum + r.stars);
    return GithubProfile(
      login: user['login'] as String,
      name: user['name'] as String?,
      avatarUrl: user['avatar_url'] as String,
      bio: user['bio'] as String?,
      publicRepos: (user['public_repos'] as int?) ?? 0,
      followers: (user['followers'] as int?) ?? 0,
      totalStars: stars,
      topRepos: parsedRepos.take(3).toList(),
    );
  }
}

class GithubRepo {
  final String name;
  final String fullName; // owner/repo
  final int stars;
  final int forks;
  final String? language;
  final String? description;
  final String? htmlUrl;

  GithubRepo({
    required this.name,
    this.fullName = '',
    required this.stars,
    this.forks = 0,
    this.language,
    this.description,
    this.htmlUrl,
  });

  factory GithubRepo.fromJson(Map<String, dynamic> json) => GithubRepo(
        name: json['name'] as String,
        fullName: (json['full_name'] as String?) ?? '',
        stars: (json['stargazers_count'] as int?) ?? 0,
        forks: (json['forks_count'] as int?) ?? 0,
        language: json['language'] as String?,
        description: json['description'] as String?,
        htmlUrl: json['html_url'] as String?,
      );
}
