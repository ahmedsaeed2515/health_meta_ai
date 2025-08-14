import 'package:cloud_firestore/cloud_firestore.dart';

class ChatFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> sendMessage({
    required String roomId,
    required String text,
    required String senderId,
    required String recipientId,
  }) async {
    final DocumentReference<Map<String, dynamic>> roomRef =
        _db.collection('chatRooms').doc(roomId);
    final DocumentReference<Map<String, dynamic>> msgRef =
        roomRef.collection('messages').doc();

    await _db.runTransaction((Transaction tx) async {
      tx.set(msgRef, <String, Object>{
        'text': text,
        'senderId': senderId,
        'recipientId': recipientId,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });
      tx.set(
          roomRef,
          <String, Object>{
            'users': <String>[senderId, recipientId],
            'lastMessage': text,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(String roomId) {
    return _db
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
