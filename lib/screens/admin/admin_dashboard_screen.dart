import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Admin Dashboard',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
            Card(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.06),
              child: ListTile(
                leading: Icon(Icons.people,
                    color: Theme.of(context).colorScheme.primary),
                title: Text(
                  'User Submissions',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                subtitle: Text(
                  'View all user health queries and submissions.',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7)),
                ),
                onTap: () {},
              ),
            ),
            Card(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.06),
              child: ListTile(
                leading: Icon(Icons.chat,
                    color: Theme.of(context).colorScheme.secondary),
                title: Text('Live Chat',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface)),
                subtitle: Text(
                  'Respond to patient/doctor chats.',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7)),
                ),
                onTap: () {},
              ),
            ),
            Card(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.06),
              child: ListTile(
                leading: Icon(Icons.analytics,
                    color: Theme.of(context).colorScheme.tertiary),
                title: Text(
                  'Statistics & Analytics',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                subtitle: Text(
                  'View app usage and health analytics.',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7)),
                ),
                onTap: () {},
              ),
            ),
            Card(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.06),
              child: ListTile(
                leading: Icon(Icons.report,
                    color: Theme.of(context).colorScheme.error),
                title: Text(
                  'Complaints',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                subtitle: Text(
                  'Review and manage user complaints.',
                  style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7)),
                ),
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
