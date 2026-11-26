class TvShow {
  final int id;
  final String name;
  final String posterMedium;
  final double ratingAverage;
  final List<String> genres;
  final String language;
  final String status;
  final String premiered;
  final String summary;

  TvShow({
    required this.id,
    required this.name,
    required this.posterMedium,
    required this.ratingAverage,
    required this.genres,
    required this.language,
    required this.status,
    required this.premiered,
    required this.summary,
  });

  factory TvShow.fromJson(Map<String, dynamic> json) {
    final imageMap = json['image'] as Map<String, dynamic>?;
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final rawSummary = (json['summary'] as String?) ?? 'Tidak ada sinopsis.';
    final cleanSummary = rawSummary.replaceAll(RegExp(r'<[^>]*>'), '').trim();

    return TvShow(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Tanpa Judul',
      posterMedium: imageMap?['medium'] ??
          'https://via.placeholder.com/210x295/1A1E22/FFFFFF?text=No+Image',
      ratingAverage: (ratingMap?['average'] as num?)?.toDouble() ?? 0.0,
      genres: List<String>.from(json['genres'] ?? []),
      language: json['language'] ?? '-',
      status: json['status'] ?? '-',
      premiered: json['premiered'] ?? '-',
      summary: cleanSummary.isEmpty ? 'Tidak ada sinopsis.' : cleanSummary,
    );
  }
}