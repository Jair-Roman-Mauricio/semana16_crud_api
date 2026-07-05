/// Proyecto publicado por un desarrollador (entidad principal del CRUD).
class CodeBlock {
  final int? id;
  final String title;
  final String description;
  final String category; // App Móvil | App Web | Backend / API | E-commerce | IA / ML
  final String techStack;
  final double price;
  final int supportHours; // 0 = sin soporte ofrecido
  final bool supportRequired; // true = el comprador DEBE pagar el soporte
  final String githubUser;
  final String? githubRepo;
  final String status; // disponible | vendido
  final String createdAt;

  CodeBlock({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.techStack,
    required this.price,
    this.supportHours = 0,
    this.supportRequired = false,
    required this.githubUser,
    this.githubRepo,
    this.status = 'disponible',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'tech_stack': techStack,
        'price': price,
        'support_hours': supportHours,
        'support_required': supportRequired ? 1 : 0,
        'github_user': githubUser,
        'github_repo': githubRepo,
        'status': status,
        'created_at': createdAt,
      };

  factory CodeBlock.fromMap(Map<String, dynamic> map) => CodeBlock(
        id: map['id'] as int?,
        title: map['title'] as String,
        description: map['description'] as String,
        category: map['category'] as String,
        techStack: map['tech_stack'] as String,
        price: (map['price'] as num).toDouble(),
        supportHours: (map['support_hours'] as int?) ?? 0,
        supportRequired: (map['support_required'] as int?) == 1,
        githubUser: map['github_user'] as String,
        githubRepo: map['github_repo'] as String?,
        status: map['status'] as String,
        createdAt: map['created_at'] as String,
      );

  CodeBlock copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? techStack,
    double? price,
    int? supportHours,
    bool? supportRequired,
    String? githubUser,
    String? githubRepo,
    String? status,
    String? createdAt,
  }) =>
      CodeBlock(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        techStack: techStack ?? this.techStack,
        price: price ?? this.price,
        supportHours: supportHours ?? this.supportHours,
        supportRequired: supportRequired ?? this.supportRequired,
        githubUser: githubUser ?? this.githubUser,
        githubRepo: githubRepo ?? this.githubRepo,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );

  static const List<String> categories = [
    'App Móvil',
    'App Web',
    'Backend / API',
    'E-commerce',
    'IA / ML',
  ];

  /// Tarifa por hora de soporte/mantenimiento del proyecto (USD).
  static const double supportHourlyRate = 50.0;

  /// ¿El proyecto ofrece horas de soporte?
  bool get hasSupport => supportHours > 0;

  /// Costo del soporte (mantenimiento) si se incluye.
  double get supportCost => supportHours * supportHourlyRate;

  /// Total mínimo a pagar: precio + soporte solo si es obligatorio.
  double get baseTotal => price + (supportRequired ? supportCost : 0);

  /// Total según el comprador incluya o no el soporte opcional.
  double totalWith(bool includeSupport) =>
      price + (includeSupport ? supportCost : 0);
}
