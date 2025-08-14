import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String senderPhone;
  final String text;
  final DateTime timestamp;
  final bool read;

  MessageModel({
    required this.senderPhone,
    required this.text,
    required this.timestamp,
    required this.read,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) => MessageModel(
        senderPhone: map['senderPhone'],
        text: map['text'],
        timestamp: (map['timestamp'] as Timestamp).toDate(),
        read: map['read'] ?? false,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'senderPhone': senderPhone,
        'text': text,
        'timestamp': timestamp,
        'read': read,
      };
}
