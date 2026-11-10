/// Model data representasi artikel kesehatan B-CARE.
class Article {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final DateTime publishedAt;
  final int readMinutes;
  final String summary;
  final List<ArticleSection> sections;

  const Article({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.publishedAt,
    required this.readMinutes,
    required this.summary,
    required this.sections,
  });

  /// Menggabungkan seluruh paragraf menjadi satu string teks jika dibutuhkan
  String get fullContent {
    final buffer = StringBuffer();
    for (final section in sections) {
      if (section.heading != null && section.heading!.trim().isNotEmpty) {
        buffer.writeln(section.heading);
        buffer.writeln();
      }
      for (final paragraph in section.paragraphs) {
        buffer.writeln(paragraph);
        buffer.writeln();
      }
    }
    return buffer.toString().trim();
  }
}

/// Bagian/seksi di dalam satu artikel kesehatan.
class ArticleSection {
  /// Subjudul (H2) bagian artikel, bernilai null untuk paragraf pembuka
  final String? heading;

  /// Paragraf teks di bawah subjudul
  final List<String> paragraphs;

  const ArticleSection({
    this.heading,
    required this.paragraphs,
  });
}

