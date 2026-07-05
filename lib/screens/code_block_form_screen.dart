import 'package:flutter/material.dart';

import '../data/code_block_repository.dart';
import '../models/code_block.dart';
import '../models/github_profile.dart';
import '../services/auth_service.dart';
import '../services/github_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_background.dart';
import '../widgets/github_profile_card.dart';

/// Formulario CREATE / UPDATE de un proyecto. El desarrollador DEBE adjuntar
/// el repositorio de GitHub donde vive el código (se verifica vía API).
class CodeBlockFormScreen extends StatefulWidget {
  final CodeBlock? existing;
  const CodeBlockFormScreen({super.key, this.existing});

  @override
  State<CodeBlockFormScreen> createState() => _CodeBlockFormScreenState();
}

class _CodeBlockFormScreenState extends State<CodeBlockFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = CodeBlockRepository();
  final _github = GithubService();

  late final TextEditingController _title;
  late final TextEditingController _desc;
  late final TextEditingController _stack;
  late final TextEditingController _price;
  late final TextEditingController _hours;
  late final TextEditingController _user;
  late final TextEditingController _repoUrl;

  String _category = CodeBlock.categories.first;
  bool _supportRequired = false; // ¿el comprador debe pagar el soporte?
  bool _saving = false;
  bool _verifying = false;
  GithubProfile? _profile;
  GithubRepo? _verifiedRepo; // repo confirmado en GitHub (obligatorio)
  String? _verifyMsg;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    // El autor por defecto es el usuario de GitHub de la sesión iniciada.
    final sessionUser = AuthService.instance.currentSession?.githubUser ?? '';
    _title = TextEditingController(text: e?.title ?? '');
    _desc = TextEditingController(text: e?.description ?? '');
    _stack = TextEditingController(text: e?.techStack ?? '');
    _price = TextEditingController(text: e?.price.toStringAsFixed(0) ?? '');
    _hours = TextEditingController(
        text: (e != null && e.supportHours > 0)
            ? e.supportHours.toString()
            : '');
    _user = TextEditingController(text: e?.githubUser ?? sessionUser);
    _repoUrl = TextEditingController(text: e?.githubRepo ?? '');
    if (e != null) {
      _category = e.category;
      _supportRequired = e.supportRequired;
    }
    // Rebuild de las opciones de soporte al cambiar las horas.
    _hours.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_title, _desc, _stack, _price, _hours, _user, _repoUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Extrae (owner, repo) de una URL, de "owner/repo" o de un nombre suelto.
  (String, String) _parseOwnerRepo() {
    var input = _repoUrl.text.trim();
    var owner = _user.text.trim();

    if (input.contains('github.com')) {
      final path = input.split('github.com/').last;
      final parts =
          path.split('/').where((p) => p.trim().isNotEmpty).toList();
      if (parts.length >= 2) {
        owner = parts[0];
        input = parts[1].replaceAll('.git', '');
      }
    } else if (input.contains('/')) {
      final parts =
          input.split('/').where((p) => p.trim().isNotEmpty).toList();
      if (parts.length >= 2) {
        owner = parts[0];
        input = parts[1];
      }
    }
    return (owner, input.replaceAll('.git', ''));
  }

  /// Verifica el autor y, sobre todo, que el REPOSITORIO adjunto exista.
  Future<void> _verify() async {
    final (owner, repo) = _parseOwnerRepo();
    if (owner.isEmpty) {
      setState(() => _verifyMsg = 'Ingresa un usuario de GitHub.');
      return;
    }
    if (repo.isEmpty) {
      setState(() => _verifyMsg = 'Adjunta el repositorio donde está el código.');
      return;
    }

    setState(() {
      _verifying = true;
      _verifyMsg = null;
      _profile = null;
      _verifiedRepo = null;
    });

    try {
      final profile = await _github.fetchProfile(owner);
      if (profile == null) {
        setState(() => _verifyMsg = 'Usuario "$owner" no encontrado en GitHub.');
        return;
      }
      final repoData = await _github.fetchRepo(owner, repo);
      if (repoData == null) {
        setState(() {
          _profile = profile;
          _verifyMsg =
              'El repositorio "$owner/$repo" no existe o es privado.';
        });
        return;
      }
      // Éxito: normaliza los campos con lo confirmado por GitHub.
      setState(() {
        _profile = profile;
        _verifiedRepo = repoData;
        _user.text = owner;
        _repoUrl.text = repoData.name;
      });
    } on GithubException catch (e) {
      setState(() => _verifyMsg = e.message);
    } catch (_) {
      setState(() => _verifyMsg = 'Sin conexión con GitHub.');
    } finally {
      setState(() => _verifying = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Obligatorio: el repositorio debe estar verificado en GitHub.
    if (_verifiedRepo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Verifica tu repositorio en GitHub antes de publicar el proyecto.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final now = widget.existing?.createdAt ?? DateTime.now().toIso8601String();
    final block = CodeBlock(
      id: widget.existing?.id,
      title: _title.text.trim(),
      description: _desc.text.trim(),
      category: _category,
      techStack: _stack.text.trim(),
      price: double.tryParse(_price.text.trim()) ?? 0,
      supportHours: int.tryParse(_hours.text.trim()) ?? 0,
      supportRequired:
          (int.tryParse(_hours.text.trim()) ?? 0) > 0 && _supportRequired,
      githubUser: _user.text.trim(),
      githubRepo: _repoUrl.text.trim(),
      status: widget.existing?.status ?? 'disponible',
      createdAt: now,
    );

    if (_isEdit) {
      await _repo.update(block);
    } else {
      await _repo.create(block);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_isEdit ? 'Editar proyecto' : 'Publicar proyecto'),
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                _field(_title, 'Título del proyecto', required: true),
                _field(_desc, 'Descripción', maxLines: 3, required: true),
                _categoryDropdown(),
                _field(_stack, 'Tech stack (ej. Node, Docker)',
                    required: true),
                Row(
                  children: [
                    Expanded(
                      child: _field(_price, 'Precio (USD)',
                          keyboard: TextInputType.number, required: true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(_hours, 'Horas soporte (opcional)',
                          keyboard: TextInputType.number),
                    ),
                  ],
                ),
                _supportOptions(),
                const SizedBox(height: 8),
                _repoSectionHeader(),
                const SizedBox(height: 12),
                _field(_user, 'Usuario de GitHub (autor)', required: true),
                _field(_repoUrl,
                    'Repositorio (nombre, owner/repo o URL) *',
                    required: true),
                const SizedBox(height: 8),
                _verifyButton(),
                if (_verifyMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(_verifyMsg!,
                      style: const TextStyle(color: Colors.orangeAccent)),
                ],
                if (_verifiedRepo != null) ...[
                  const SizedBox(height: 12),
                  _repoCard(_verifiedRepo!),
                ],
                if (_profile != null) ...[
                  const SizedBox(height: 12),
                  GithubProfileCard(profile: _profile!),
                ],
                const SizedBox(height: 24),
                _saveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Opciones de soporte: solo aplican si el dev ofrece horas (> 0).
  Widget _supportOptions() {
    final hours = int.tryParse(_hours.text.trim()) ?? 0;
    if (hours <= 0) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 14),
        child: Text(
          'Sin horas de soporte: el comprador solo paga el proyecto.',
          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
        ),
      );
    }
    final cost = hours * CodeBlock.supportHourlyRate;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassContainer(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          value: _supportRequired,
          activeThumbColor: Theme.of(context).colorScheme.primary,
          onChanged: (v) => setState(() => _supportRequired = v),
          title: Text(
            _supportRequired
                ? 'Soporte obligatorio'
                : 'Soporte opcional',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            _supportRequired
                ? 'El comprador DEBE pagar \$${cost.toStringAsFixed(0)} '
                    'por $hours h de soporte.'
                : 'El comprador decide si añade \$${cost.toStringAsFixed(0)} '
                    'de soporte al pagar.',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _repoSectionHeader() {
    return Row(
      children: [
        Icon(Icons.folder_special_outlined,
            color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Adjunta tu repositorio (obligatorio)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
      ],
    );
  }

  /// Tarjeta que confirma el repositorio verificado en GitHub.
  Widget _repoCard(GithubRepo repo) {
    final primary = Theme.of(context).colorScheme.primary;
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  repo.fullName.isNotEmpty ? repo.fullName : repo.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (repo.description != null && repo.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(repo.description!, style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star, size: 15, color: Colors.amber),
              const SizedBox(width: 4),
              Text('${repo.stars}', style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 16),
              const Icon(Icons.call_split, size: 15),
              const SizedBox(width: 4),
              Text('${repo.forks}', style: const TextStyle(fontSize: 12)),
              const Spacer(),
              if (repo.language != null)
                Text(repo.language!,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType? keyboard,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassContainer(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboard,
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null
              : null,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _categoryDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassContainer(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DropdownButtonFormField<String>(
          initialValue: _category,
          isExpanded: true,
          dropdownColor: Theme.of(context).colorScheme.surface,
          decoration: const InputDecoration(
              labelText: 'Categoría', border: InputBorder.none),
          items: CodeBlock.categories
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
      ),
    );
  }

  Widget _verifyButton() {
    return OutlinedButton.icon(
      onPressed: _verifying ? null : _verify,
      icon: _verifying
          ? const SizedBox(
              width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.verified_outlined),
      label: Text(_verifying
          ? 'Verificando…'
          : 'Verificar repositorio en GitHub'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _saveButton() {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: _saving ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
        ),
        child: _saving
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(_isEdit ? 'Guardar cambios' : 'Publicar proyecto',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
