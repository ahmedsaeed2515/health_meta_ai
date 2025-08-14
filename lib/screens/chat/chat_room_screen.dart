import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatRoomScreen extends StatefulWidget {
  final String roomId;
  const ChatRoomScreen({super.key, required this.roomId});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _controller = TextEditingController();
  bool isOtherTyping = false;

  @override
  Widget build(BuildContext context) {
    final String myPhone =
        FirebaseAuth.instance.currentUser?.phoneNumber ?? 'guest';
    // استخراج رقم الطرف الآخر من roomId
    final List<String> phones = widget.roomId.split('_');
    final String otherPhone =
        phones.firstWhere((String p) => p != myPhone, orElse: () => '');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Chat Room',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.onSurface),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Column(
            children: <Widget>[
              // حالة "يكتب الآن"
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('chatRooms')
                    .doc(widget.roomId)
                    .snapshots(),
                builder: (BuildContext context,
                    AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>>
                        snapshot) {
                  final Map<String, dynamic>? data = snapshot.data?.data();
                  final bool typing =
                      data != null && data['typing'] == otherPhone;
                  return typing
                      ? const Padding(
                          padding: EdgeInsets.only(bottom: 2),
                          child: Text('يكتب الآن...',
                              style: TextStyle(color: Colors.greenAccent)),
                        )
                      : const SizedBox(height: 2);
                },
              ),
              // حالة "متصل الآن" و"آخر ظهور"
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherPhone)
                    .snapshots(),
                builder: (BuildContext context,
                    AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>>
                        snapshot) {
                  final Map<String, dynamic>? data = snapshot.data?.data();
                  final bool isOnline = data?['isOnline'] == true;
                  final Timestamp? lastSeen = data?['lastSeen'] as Timestamp?;
                  String status;
                  if (isOnline) {
                    status = 'متصل الآن';
                  } else if (lastSeen != null) {
                    final DateTime dt = lastSeen.toDate();
                    status =
                        'آخر ظهور: ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
                  } else {
                    status = '';
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(status,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 13)),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('chatRooms')
                  .doc(widget.roomId)
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (BuildContext context,
                  AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                    snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (BuildContext context, int i) {
                    final Map<String, dynamic> m = docs[i].data();
                    final bool isMe = m['senderPhone'] == myPhone;
                    final DateTime time = m['timestamp'] is Timestamp
                        ? (m['timestamp'] as Timestamp).toDate()
                        : DateTime.now();
                    return Row(
                      mainAxisAlignment: isMe
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      children: <Widget>[
                        if (!isMe)
                          const CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.person, size: 18),
                          ),
                        Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.7),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.7)
                                : Theme.of(context)
                                    .colorScheme
                                    .surface
                                    .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(m['text'] ?? '',
                                  style: TextStyle(
                                      color: isMe
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onPrimary
                                          : Theme.of(context)
                                              .colorScheme
                                              .onSurface)),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.6)),
                                  ),
                                  if (isMe && m['read'] == true)
                                    Icon(Icons.done_all,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        size: 14),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isMe)
                          const CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.person, size: 18),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration:
                          InputDecoration(hintText: tr('Type a message')),
                      onChanged: (String val) async {
                        // عند الكتابة، حدث حالة الكتابة في chatRoom
                        final DocumentReference<Map<String, dynamic>> roomRef =
                            FirebaseFirestore.instance
                                .collection('chatRooms')
                                .doc(widget.roomId);
                        final DocumentReference<Map<String, dynamic>> userRef =
                            FirebaseFirestore.instance
                                .collection('users')
                                .doc(myPhone);
                        if (val.isNotEmpty) {
                          await roomRef.set(
                              <String, dynamic>{'typing': myPhone},
                              SetOptions(merge: true));
                          await userRef.set(<String, dynamic>{
                            'isOnline': true,
                            'lastSeen': FieldValue.serverTimestamp()
                          }, SetOptions(merge: true));
                        } else {
                          await roomRef.set(<String, dynamic>{'typing': ''},
                              SetOptions(merge: true));
                          await userRef.set(<String, dynamic>{
                            'isOnline': true,
                            'lastSeen': FieldValue.serverTimestamp()
                          }, SetOptions(merge: true));
                        }
                      },
                      onEditingComplete: () async {
                        // عند الانتهاء من الكتابة
                        final DocumentReference<Map<String, dynamic>> roomRef =
                            FirebaseFirestore.instance
                                .collection('chatRooms')
                                .doc(widget.roomId);
                        final DocumentReference<Map<String, dynamic>> userRef =
                            FirebaseFirestore.instance
                                .collection('users')
                                .doc(myPhone);
                        await roomRef.set(<String, dynamic>{'typing': ''},
                            SetOptions(merge: true));
                        await userRef.set(<String, dynamic>{
                          'isOnline': false,
                          'lastSeen': FieldValue.serverTimestamp()
                        }, SetOptions(merge: true));
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () async {
                      final String text = _controller.text.trim();
                      if (text.isEmpty) return;
                      _controller.clear();
                      final FieldValue now = FieldValue.serverTimestamp();
                      final DocumentReference<Map<String, dynamic>> roomRef =
                          FirebaseFirestore.instance
                              .collection('chatRooms')
                              .doc(widget.roomId);
                      await roomRef
                          .collection('messages')
                          .add(<String, dynamic>{
                        'text': text,
                        'senderPhone': myPhone,
                        'timestamp': now,
                        'read': false,
                      });
                      await roomRef.set(<String, dynamic>{
                        'lastMessage': text,
                        'updatedAt': now,
                        'typing': '', // إيقاف حالة الكتابة بعد الإرسال
                      }, SetOptions(merge: true));
                    },
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
