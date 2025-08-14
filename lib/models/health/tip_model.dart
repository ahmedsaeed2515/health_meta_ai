class TipModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;

  TipModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
  });

  factory TipModel.fromMap(String id, Map<String, dynamic> data) {
    return TipModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }
}
