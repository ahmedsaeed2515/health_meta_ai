import 'package:flutter/material.dart';
import '../../models/chat/chat_message_model.dart';
import '../../services/api/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();
  List<ChatMessage> _messages = <ChatMessage>[];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Stream chat history
  Stream<List<ChatMessage>> streamChatHistory() {
    return _chatService.streamChatHistory();
  }

  // Send a message
  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    updateState(isLoading: true);

    try {
      await _chatService.sendMessage(message);
      // Messages will be updated via stream
    } catch (e) {
      _error = e.toString();
    } finally {
      updateState(isLoading: false);
    }
  }

  // Get chat suggestions
  List<String> getChatSuggestions() {
    return _chatService.getChatSuggestions();
  }

  // Search messages
  Future<List<ChatMessage>> searchMessages(String query) async {
    return await _chatService.searchMessages(query);
  }

  // Clear chat history
  Future<void> clearChatHistory() async {
    try {
      await _chatService.clearChatHistory();
      _messages.clear();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Update messages from stream
  void updateMessages(List<ChatMessage> messages) {
    _messages = messages;
    notifyListeners();
  }

  // Set loading state
  void updateState({bool? isLoading, String? error}) {
    if (isLoading != null) _isLoading = isLoading;
    if (error != null) _error = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
