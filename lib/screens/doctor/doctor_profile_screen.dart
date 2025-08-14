import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:health_meta/models/doctor/doctor_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_meta/utils/helpers/room_id.dart';

class DoctorProfileScreen extends StatelessWidget {
  final DoctorModel doctor;
  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          doctor.name,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 36,
                  backgroundImage: CachedNetworkImageProvider(doctor.imageUrl),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(doctor.name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(doctor.specialty,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary)),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          Icon(Icons.star,
                              color: Theme.of(context).colorScheme.secondary,
                              size: 18),
                          const SizedBox(width: 4),
                          Text(doctor.rating.toStringAsFixed(1)),
                          const SizedBox(width: 12),
                          Text('${doctor.experienceYears} yrs exp'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _infoTile(context, icon: Icons.phone, label: doctor.phone),
            _infoTile(context, icon: Icons.location_on, label: doctor.location),
            const SizedBox(height: 12),
            Text('About',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary)),
            const SizedBox(height: 6),
            Text(doctor.description),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('تحدث مع الطبيب'),
                onPressed: () async {
                  final User? user = FirebaseAuth.instance.currentUser ??
                      (await FirebaseAuth.instance.signInAnonymously()).user;
                  if (user == null) return;
                  final String currentUserId = user.uid;
                  final String roomId = composeRoomId(currentUserId, doctor.id);
                  Navigator.of(context).pushNamed('/doctor_chat_room',
                      arguments: <String, Object>{
                        'roomId': roomId,
                        'doctor': doctor,
                        'currentUserId': currentUserId,
                      });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // composeRoomId moved to utils/helpers/room_id.dart

  Widget _infoTile(BuildContext context,
      {required IconData icon, required String label}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          // Use theme color for leading icons in info tiles
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
