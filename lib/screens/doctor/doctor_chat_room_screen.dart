import 'package:flutter/material.dart';
import 'package:health_meta/models/doctor/doctor_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_meta/services/chat/chat_firestore_service.dart';

class DoctorChatRoomScreen extends StatefulWidget {
  final String roomId;
  final DoctorModel doctor;
  final String currentUserId;
  const DoctorChatRoomScreen(
      {super.key,
      required this.roomId,
      required this.doctor,
      required this.currentUserId});

  @override
  State<DoctorChatRoomScreen> createState() => _DoctorChatRoomScreenState();
}

class _DoctorChatRoomScreenState extends State<DoctorChatRoomScreen> {
  final ChatFirestoreService _chat = ChatFirestoreService();
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          widget.doctor.name,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _chat.watchMessages(widget.roomId),
              builder: (BuildContext context,
                  AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
                final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                    snapshot.data?.docs ??
                        const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                return ListView.builder(
                  reverse: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  itemCount: docs.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Map<String, dynamic> m = docs[index].data();
                    final bool isMe = m['senderId'] == widget.currentUserId;
                    final DateTime time = (m['timestamp'] is Timestamp)
                        ? (m['timestamp'] as Timestamp).toDate()
                        : DateTime.now();
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.7),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.2)
                              : Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: isMe
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.blueAccent,
                              width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              (m['text'] as String?) ?? '',
                              style: TextStyle(
                                  color: isMe
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurface),
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 10),
                              ),
                            )
                          ],
                        ),
                      ),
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
                          const InputDecoration(hintText: 'اكتب رسالة...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final String text = _controller.text.trim();
                      if (text.isEmpty) return;
                      _controller.clear();
                      _chat.sendMessage(
                        roomId: widget.roomId,
                        text: text,
                        senderId: widget.currentUserId,
                        recipientId: widget.doctor.id,
                      );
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
