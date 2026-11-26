class WatchListCategory {
  final int? id;
  final String name;

  WatchListCategory({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory WatchListCategory.fromMap(Map<String, dynamic> map) =>
      WatchListCategory(id: map['id'], name: map['name']);
}