import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String title;
  final String? body;
  final String? imageUrl;
  final DateTime createdAt;
  final bool read;

  AppNotification({
    required this.id,
    required this.title,
    this.body,
    this.imageUrl,
    required this.createdAt,
    required this.read,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> data) {
    return AppNotification(
      id: id,
      title: data['title'] ?? '',
      body: data['body'],
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      read: data['read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'read': read,
    };
  }
}
