// ...existing code...
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String text;
  final String sender; // 'user' or 'ai'
  final DateTime timestamp;
  final String language;
  final String? imageUrl;
  final List<String>? links;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    required this.language,
    this.imageUrl,
    this.links,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    return ChatMessage(
      id: id,
      text: data['text'] ?? '',
      sender: data['sender'] ?? 'ai',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      language: data['language'] ?? 'ar',
      imageUrl: data['imageUrl'],
      links: (data['links'] as List?)?.map((e) => e.toString()).toList(),
    );
  }
}
