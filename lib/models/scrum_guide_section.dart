class ScrumGuideSection {
  final String id;
  final String category; // 'Overview', 'Team', 'Events', 'Artifacts'
  final String categoryVi;
  final String titleEn;
  final String titleVi;
  final String contentEn;
  final String contentVi;
  final List<String> examTips; // Mẹo và bẫy thi PSM I thực tế liên quan đến mục này

  const ScrumGuideSection({
    required this.id,
    required this.category,
    required this.categoryVi,
    required this.titleEn,
    required this.titleVi,
    required this.contentEn,
    required this.contentVi,
    this.examTips = const [],
  });

  factory ScrumGuideSection.fromMap(Map<String, dynamic> map) {
    return ScrumGuideSection(
      id: map['id'] as String,
      category: map['category'] as String,
      categoryVi: map['categoryVi'] as String? ?? '',
      titleEn: map['titleEn'] as String,
      titleVi: map['titleVi'] as String,
      contentEn: map['contentEn'] as String,
      contentVi: map['contentVi'] as String,
      examTips: (map['examTips'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'categoryVi': categoryVi,
      'titleEn': titleEn,
      'titleVi': titleVi,
      'contentEn': contentEn,
      'contentVi': contentVi,
      'examTips': examTips,
    };
  }
}

