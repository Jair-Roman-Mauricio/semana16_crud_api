import 'package:flutter/material.dart';
import '../models/github_profile.dart';
import 'glass_container.dart';

/// Tarjeta que muestra el perfil verificado de GitHub (autoría del código).
class GithubProfileCard extends StatelessWidget {
  final GithubProfile profile;
  const GithubProfileCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundImage: NetworkImage(profile.avatarUrl),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.name ?? profile.login,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.verified, color: primary, size: 18),
                      ],
                    ),
                    Text('@${profile.login}',
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          if (profile.bio != null && profile.bio!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(profile.bio!, style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat(context, '${profile.publicRepos}', 'Repos'),
              _stat(context, '${profile.totalStars}', 'Estrellas'),
              _stat(context, '${profile.followers}', 'Followers'),
            ],
          ),
          if (profile.topRepos.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Top repos',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            ...profile.topRepos.map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 13, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${r.stars}',
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(r.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    if (r.language != null)
                      Text(r.language!,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) => Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.primary)),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
}
