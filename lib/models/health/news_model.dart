class NewsModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime date;

  String get summary => description;

  NewsModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
  });

  factory NewsModel.fromMap(Map<String, dynamic> map) {
    return NewsModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? map['desc'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      date: map['date'] is DateTime
          ? map['date']
          : (map['date'] is String
              ? DateTime.tryParse(map['date']) ?? DateTime.now()
              : (map['date'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      (map['date'] as dynamic).millisecondsSinceEpoch,
                    )
                  : DateTime.now())),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'date': date,
    };
  }
}
