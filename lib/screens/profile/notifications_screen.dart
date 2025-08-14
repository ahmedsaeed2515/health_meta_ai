import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification/app_notification.dart';
import '../../providers/user/notifications_provider.dart';
import '../../services/database/notification_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    return ChangeNotifierProvider(
      create: (_) => NotificationsProvider(NotificationService(), uid: uid),
      child: Consumer<NotificationsProvider>(
        builder: (BuildContext context, NotificationsProvider vm, _) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.surface,
              elevation: 0,
              title: Text(
                tr('notifications'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: true,
              iconTheme:
                  IconThemeData(color: Theme.of(context).colorScheme.onSurface),
            ),
            body: StreamBuilder<List<AppNotification>>(
              stream: vm.notificationsStream,
              builder: (BuildContext context,
                  AsyncSnapshot<List<AppNotification>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final List<AppNotification> items =
                    snapshot.data ?? const <AppNotification>[];
                if (items.isEmpty) {
                  return Center(child: Text(tr('No notifications')));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (BuildContext context, int index) {
                    final AppNotification n = items[index];
                    return Dismissible(
                      key: ValueKey(n.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: Theme.of(context).colorScheme.error,
                        child: Icon(Icons.delete,
                            color: Theme.of(context).colorScheme.onError),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(tr('Delete')),
                                content: Text(tr('Delete this notification?')),
                                actions: <Widget>[
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: Text(tr('Cancel'))),
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: Text(tr('Delete'))),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) => vm.delete(n.id),
                      child: ListTile(
                        onTap: () => vm.markAsRead(n.id),
                        leading: n.imageUrl != null && n.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: CachedNetworkImage(
                                  imageUrl: n.imageUrl!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : CircleAvatar(
                                child: Icon(n.read
                                    ? Icons.notifications
                                    : Icons.notifications_active),
                              ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                              fontWeight:
                                  n.read ? FontWeight.w400 : FontWeight.w700),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (n.body?.isNotEmpty ?? false) Text(n.body!),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat.yMMMd(context.locale.toString())
                                  .add_jm()
                                  .format(n.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: n.read
                            ? null
                            : IconButton(
                                icon:
                                    const Icon(Icons.mark_email_read_outlined),
                                onPressed: () => vm.markAsRead(n.id),
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
} // import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../widgets/reminder_list_widget.dart';

// class NotificationsScreen extends StatelessWidget {
//   const NotificationsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Text(
//           tr('notifications'),
//           style: const TextStyle(color: Colors.cyanAccent),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding:
//                   const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
//               child: Text(tr('notifications'),
//                   style: const TextStyle(
//                       color: Colors.cyanAccent,
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold)),
//             ),
//             const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.notifications, color: Colors.cyanAccent, size: 64),
//                   SizedBox(height: 24),
//                 ],
//               ),
//             ),
//             const ReminderListWidget(reminders: []),
//             // يمكنك إضافة المزيد من المحتوى هنا مثل إضافة موعد جديد أو إشعار جديد
//           ],
//         ),
//       ),
//     );
//   }
// }
