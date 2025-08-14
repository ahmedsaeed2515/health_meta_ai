// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'home_screen.dart';
// import 'map_screen.dart';
// import 'ai_screen.dart';
// import 'profile_screen.dart';
// import 'notifications_screen.dart';

// class MainNavScreen extends StatefulWidget {
//   const MainNavScreen({super.key});

//   @override
//   State<MainNavScreen> createState() => _MainNavScreenState();
// }

// class _MainNavScreenState extends State<MainNavScreen> {
//   int _selectedIndex = 0;

//   final List<Widget> _widgetOptions = [
//     const HomeScreen(),
//     const MapScreen(),
//     const AiScreen(),
//     const ProfileScreen(),
//     const NotificationsScreen(),
//   ];

//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _widgetOptions[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         backgroundColor: Colors.black,
//         selectedItemColor: Colors.cyanAccent,
//         unselectedItemColor: Colors.white,
//         currentIndex: _selectedIndex,
//         onTap: _onItemTapped,
//         items: [
//           BottomNavigationBarItem(
//             icon: const Icon(Icons.home),
//             label: tr('home'),
//           ),
//           BottomNavigationBarItem(
//             icon: const Icon(Icons.map),
//             label: tr('map'),
//           ),
//           BottomNavigationBarItem(
//             icon: const Icon(Icons.smart_toy),
//             label: tr('ai'),
//           ),
//           BottomNavigationBarItem(
//             icon: const Icon(Icons.person),
//             label: tr('profile'),
//           ),
//           BottomNavigationBarItem(
//             icon: const Icon(Icons.notifications),
//             label: tr('notifications'),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import '../chat/ai_screen.dart';
import '../profile/user_info_screen.dart';
import '../chat/chat_rooms_screen.dart';
import '../health/reminder_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _selectedIndex = 0;

  Widget _widgetForIndex(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const MapScreen();
      case 2:
        return const AiScreen();
      case 3:
        return const UserInfoScreen();
      case 4:
        return const ChatRoomsScreen();
      case 5:
        final String uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
        return ReminderScreen(userId: uid);
      default:
        return const HomeScreen();
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetForIndex(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: tr('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map),
            label: tr('map'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.smart_toy),
            label: tr('ai'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: tr('profile'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: tr('Chat Rooms'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.alarm),
            label: tr('reminders'),
          ),
        ],
      ),
    );
  }
}
