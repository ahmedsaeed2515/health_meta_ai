import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:convert';

import '../../models/chat/chat_message_model.dart';
import '../../config/app_secrets.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream chat history for a user
  Stream<List<ChatMessage>> streamChatHistory() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value(<ChatMessage>[]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('chat_history')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                ChatMessage.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Send a message and get AI response
  Future<void> sendMessage(String message) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      try {
        await FirebaseAuth.instance.signInAnonymously();
      } catch (_) {}
    }
    final User? effectiveUser = _auth.currentUser;
    if (effectiveUser == null) return;

    // Create user message
    final ChatMessage userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: message,
      sender: 'user',
      timestamp: DateTime.now(),
      language: 'en', // Default language
    );

    // Save user message to Firestore
    await _saveMessage(userMessage);

    // Get AI response
    try {
      // If OpenAI key not configured, reply with informative message and stop
      if (!AppSecrets.hasOpenAI) {
        final ChatMessage aiMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text:
              'OpenAI API key not configured. Please set OPENAI_API_KEY in .env.\nمفتاح OpenAI غير مضبوط. من فضلك أضف OPENAI_API_KEY في ملف .env',
          sender: 'ai',
          timestamp: DateTime.now(),
          language: 'en',
        );
        await _saveMessage(aiMessage);
        return;
      }

      final String aiResponse = await _getAIResponse(message);

      // Create AI message
      final ChatMessage aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: aiResponse,
        sender: 'ai',
        timestamp: DateTime.now(),
        language: 'en',
      );

      // Save AI message to Firestore
      await _saveMessage(aiMessage);
    } catch (e) {
      // Handle AI error
      final ChatMessage errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text:
            'Sorry, I encountered an error. Please try again.\nعذراً، حدث خطأ أثناء معالجة الطلب. حاول مرة أخرى.',
        sender: 'ai',
        timestamp: DateTime.now(),
        language: 'en',
      );
      await _saveMessage(errorMessage);
    }
  }

  // Save message to Firestore
  Future<void> _saveMessage(ChatMessage message) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('chat_history')
        .doc(message.id)
        .set(<String, dynamic>{
      'text': message.text,
      'sender': message.sender,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'language': message.language,
      'imageUrl': message.imageUrl,
      'links': message.links,
    });
  }

  // Get AI response from OpenAI
  Future<String> _getAIResponse(String message) async {
    if (kIsWeb) {
      // EN: Avoid direct OpenAI calls from web (CORS/security). Use Cloud Function proxy.
      // AR: تجنب الاتصال المباشر من الويب بسبب CORS والأمان. استخدم Cloud Function كوسيط.
      return 'Direct OpenAI calls are disabled on Web due to CORS/security. Please use a Cloud Function proxy.\nالاتصال المباشر بـ OpenAI على الويب معطّل بسبب CORS. استخدم دالة سحابية كوسيط.';
    }
    if (!AppSecrets.hasOpenAI) {
      return 'OpenAI API key not configured. Please check your configuration.';
    }

    try {
      final http.Response response = await http
          .post(
            Uri.parse('https://api.openai.com/v1/chat/completions'),
            headers: <String, String>{
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${AppSecrets.openaiApiKey}',
            },
            body: jsonEncode(<String, Object>{
              'model': 'gpt-3.5-turbo',
              'messages': <Map<String, String>>[
                <String, String>{
                  'role': 'system',
                  'content':
                      'You are a helpful health assistant. Provide accurate, helpful health information and tips. Keep responses concise and friendly.',
                },
                <String, String>{
                  'role': 'user',
                  'content': message,
                },
              ],
              'max_tokens': 150,
              'temperature': 0.7,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ??
            'No response from AI';
      } else {
        throw Exception('Failed to get AI response: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Timeout while contacting AI service. Please try again.');
    } catch (e) {
      throw Exception('Error communicating with AI: $e');
    }
  }

  // Get chat suggestions
  List<String> getChatSuggestions() {
    return <String>[
      'What are the symptoms of diabetes?',
      'How can I improve my sleep?',
      'What foods boost immunity?',
      'How much water should I drink daily?',
      'What exercises are good for heart health?',
      'How to manage stress?',
      'What vitamins do I need?',
      'How to maintain a healthy weight?',
    ];
  }

  // Search messages by text
  Future<List<ChatMessage>> searchMessages(String query) async {
    final User? user = _auth.currentUser;
    if (user == null) return <ChatMessage>[];

    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('chat_history')
          .where('text', isGreaterThanOrEqualTo: query)
          .where('text', isLessThan: '$query\uf8ff')
          .get();

      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              ChatMessage.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      return <ChatMessage>[];
    }
  }

  // Clear chat history
  Future<void> clearChatHistory() async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('chat_history')
          .get();

      final WriteBatch batch = _firestore.batch();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      // Handle error
    }
  }
}
