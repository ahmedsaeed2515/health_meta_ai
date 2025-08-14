import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_meta/models/doctor/doctor_model.dart';
import 'package:health_meta/services/doctor/doctor_repository.dart';
import 'package:health_meta/screens/doctor/doctor_chat_room_screen.dart';

class ChatRoomsScreen extends StatelessWidget {
  const ChatRoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Chat Rooms'))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: () {
          final String? myId = FirebaseAuth.instance.currentUser?.uid;
          final CollectionReference<Map<String, dynamic>> base =
              FirebaseFirestore.instance.collection('chatRooms');
          if (myId != null && myId.isNotEmpty) {
            return base
                .where('users', arrayContains: myId)
                .orderBy('updatedAt', descending: true)
                .snapshots();
          }
          return base.orderBy('updatedAt', descending: true).snapshots();
        }(),
        builder: (BuildContext context,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
              snapshot.data?.docs ??
                  <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          if (docs.isEmpty) {
            return Center(child: Text(tr('No chat rooms')));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (BuildContext context, int i) {
              final Map<String, dynamic> d = docs[i].data();
              final String roomId = docs[i].id;
              final List<String> users =
                  (d['users'] as List?)?.cast<String>() ?? const <String>[];
              final String myId = FirebaseAuth.instance.currentUser?.uid ?? '';
              final String otherId =
                  users.firstWhere((String p) => p != myId, orElse: () => '');
              final String lastMessage = (d['lastMessage'] as String?) ?? '';
              final List<DoctorModel> doctors =
                  const DoctorRepository().listDoctors();
              final DoctorModel doctor = doctors.isNotEmpty
                  ? (doctors.firstWhere(
                      (DoctorModel doc) => doc.id == otherId,
                      orElse: () => doctors.first,
                    ))
                  : (throw Exception('No doctors configured'));
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(doctor.imageUrl),
                ),
                title: Text(doctor.name),
                subtitle: lastMessage.isNotEmpty
                    ? Text(lastMessage,
                        maxLines: 1, overflow: TextOverflow.ellipsis)
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DoctorChatRoomScreen(
                        roomId: roomId,
                        doctor: doctor,
                        currentUserId: myId,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
