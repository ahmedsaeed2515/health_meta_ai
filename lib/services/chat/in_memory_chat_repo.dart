import 'dart:async';

class InMemoryChatRepo {
  // roomId -> list of message maps
  final Map<String, List<Map<String, dynamic>>> _rooms =
      <String, List<Map<String, dynamic>>>{};
  final Map<String, StreamController<List<Map<String, dynamic>>>> _controllers =
      <String, StreamController<List<Map<String, dynamic>>>>{};

  Stream<List<Map<String, dynamic>>> watchMessages(String roomId) {
    _controllers.putIfAbsent(roomId, () => StreamController.broadcast());
    _rooms.putIfAbsent(roomId, () => <Map<String, dynamic>>[]);
    // seed current value
    scheduleMicrotask(
        () => _controllers[roomId]!.add(List.unmodifiable(_rooms[roomId]!)));
    return _controllers[roomId]!.stream;
  }

  void sendMessage({
    required String roomId,
    required String text,
    required String senderId,
    DateTime? timestamp,
  }) {
    _rooms.putIfAbsent(roomId, () => <Map<String, dynamic>>[]);
    final Map<String, Object> msg = <String, Object>{
      'text': text,
      'senderId': senderId,
      'timestamp': (timestamp ?? DateTime.now()).millisecondsSinceEpoch,
    };
    _rooms[roomId]!.add(msg);
    _controllers.putIfAbsent(roomId, () => StreamController.broadcast());
    _controllers[roomId]!.add(List.unmodifiable(_rooms[roomId]!));
  }
}
