import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

class UserSearchScreen extends StatefulWidget {
  final String myPhone;
  const UserSearchScreen({super.key, required this.myPhone});

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  String searchText = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بحث عن مستخدمين')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (String val) => setState(() => searchText = val),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('phone', isGreaterThanOrEqualTo: searchText)
                  .where('phone', isLessThanOrEqualTo: '$searchText\uf8ff')
                  .snapshots(),
              builder: (BuildContext context,
                  AsyncSnapshot<QuerySnapshot<Object?>> snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final List<QueryDocumentSnapshot<Object?>> docs = snapshot
                    .data!.docs
                    .where((QueryDocumentSnapshot<Object?> doc) =>
                        doc['phone'] != widget.myPhone)
                    .toList();
                if (docs.isEmpty) {
                  return const Center(child: Text('لا يوجد نتائج'));
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (BuildContext context, int i) {
                    final UserModel user = UserModel.fromMap(
                        docs[i].data() as Map<String, dynamic>);
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(user.displayName),
                      subtitle: Text(user.phone),
                      onTap: () {
                        final List<String> sorted = <String>[
                          widget.myPhone,
                          user.phone
                        ]..sort();
                        final String chatRoomId = '${sorted[0]}_${sorted[1]}';
                        Navigator.pushNamed(context, '/chat_room',
                            arguments: chatRoomId);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
