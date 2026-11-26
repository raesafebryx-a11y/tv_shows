class SavedSeries {
  final int? id;
  final int showId;
  final int listId;
  final String title;
  final String poster;
  final String lastEpisode;
  final String reviewNote;

  SavedSeries({
    this.id,
    required this.showId,
    required this.listId,
    required this.title,
    required this.poster,
    required this.lastEpisode,
    required this.reviewNote,
  });

  // Mengubah data ke Map untuk disimpan ke SharedPreferences / Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'show_id': showId,
      'list_id': listId,
      'title': title,
      'poster': poster,
      'last_episode': lastEpisode,
      'review_note': reviewNote,
    };
  }

  // Mengambil data dari Map
  factory SavedSeries.fromMap(Map<String, dynamic> map) {
    return SavedSeries(
      id: map['id'],
      showId: map['show_id'] ?? map['showId'],
      listId: map['list_id'] ?? map['listId'],
      title: map['title'] ?? '',
      poster: map['poster'] ?? '',
      lastEpisode: map['last_episode'] ?? map['lastEpisode'] ?? 'S01E01',
      reviewNote: map['review_note'] ?? map['reviewNote'] ?? '',
    );
  }
}
