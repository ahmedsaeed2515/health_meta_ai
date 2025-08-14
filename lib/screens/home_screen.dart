import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;

// نموذج الطبيب
class Doctor {
  final String name;
  final String phone;
  final String specialty;
  final String? imageUrl;
  final double rating;
  final DateTime lastActive;

  Doctor({
    required this.name,
    required this.phone,
    required this.specialty,
    this.imageUrl,
    required this.rating,
    required this.lastActive,
  });
}

// بيانات أطباء وهمية
final List<Doctor> fakeDoctors = List.generate(30, (int i) {
  final List<String> specialties = <String>[
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
    'Pediatrician',
    'Dentist',
    'Orthopedic',
    'Psychiatrist',
    'Ophthalmologist',
    'Surgeon',
    'Oncologist'
  ];
  return Doctor(
    name: 'Dr. ${<String>[
      'Ahmed',
      'Sara',
      'Mohamed',
      'Laila',
      'Omar',
      'Nour',
      'Hassan',
      'Mona',
      'Youssef',
      'Salma'
    ][i % 10]} '
        '${<String>[
      'Ali',
      'Hassan',
      'Saeed',
      'Khaled',
      'Fahmy',
      'Tarek',
      'Samir',
      'Gamal',
      'Farouk',
      'Nabil'
    ][i % 10]}',
    phone: '+2010${(10000000 + i * 12345).toString().padLeft(8, '0')}',
    specialty: specialties[i % specialties.length],
    imageUrl: i % 3 == 0
        ? null
        : 'https://randomuser.me/api/portraits/med/${i % 2 == 0 ? 'men' : 'women'}/${i % 100}.jpg',
    rating: 3.0 + (i % 3) + (i % 5) * 0.2,
    lastActive: DateTime.now().subtract(Duration(minutes: i * 17)),
  );
});

class LegacyHomeScreen extends StatelessWidget {
  const LegacyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isRtl = context.locale.languageCode == 'ar';

    return Directionality(
      textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            children: <Widget>[
              Icon(Icons.health_and_safety,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                tr('app_name'),
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.notifications,
                  color: Theme.of(context).colorScheme.onSurface),
              onPressed: () {},
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(
              tr('welcome_title'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            QuickCardsSection(isRtl: isRtl),
            const SizedBox(height: 24),
            const DoctorSection(), // قسم الأطباء مع البحث والبطاقات
            const SizedBox(height: 24),
            HealthNewsSection(isRtl: isRtl),
            const SizedBox(height: 24),
            HealthSuggestionsSection(isRtl: isRtl),
          ],
        ),
      ),
    );
  }
}

// Quick Cards Section
class QuickCardsSection extends StatelessWidget {
  final bool isRtl;
  const QuickCardsSection({super.key, required this.isRtl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _quickCard(Icons.smart_toy, isRtl ? 'المساعد الذكي' : 'AI Assistant'),
          _quickCard(Icons.map, isRtl ? 'الخريطة' : 'Map'),
          _quickCard(Icons.local_pharmacy, isRtl ? 'صيدلية' : 'Pharmacy'),
          _quickCard(Icons.medical_services, isRtl ? 'أطباء' : 'Doctors'),
          _quickCard(Icons.person, isRtl ? 'الملف الشخصي' : 'Profile'),
        ],
      ),
    );
  }

  Widget _quickCard(IconData icon, String label) {
    return Builder(
      builder: (BuildContext context) => Container(
        width: 90,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: Theme.of(context).colorScheme.primary, width: 2),
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                blurRadius: 8),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Doctor Section with search & grid
class DoctorSection extends StatefulWidget {
  const DoctorSection({super.key});

  @override
  State<DoctorSection> createState() => _DoctorSectionState();
}

class _DoctorSectionState extends State<DoctorSection> {
  String searchText = '';
  List<Doctor> filteredDoctors = fakeDoctors;

  void _filterDoctors(String text) {
    setState(() {
      searchText = text;
      filteredDoctors = fakeDoctors.where((Doctor doc) {
        final String query = text.toLowerCase();
        return doc.name.toLowerCase().contains(query) ||
            doc.specialty.toLowerCase().contains(query) ||
            doc.phone.contains(query);
      }).toList();
    });
  }

  String _lastActiveText(DateTime lastActive) {
    final Duration diff = DateTime.now().difference(lastActive);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} hours ago';
    } else {
      return '${diff.inDays} days ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // لا تستخدم Expanded داخل ListView, هنا حط Container أو SizedBox بارتفاع معين لو محتاج
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            tr('find_doctor'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: tr('search_by_name_specialty_phone'),
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              filled: true,
            ),
            onChanged: _filterDoctors,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 400, // أو غيرها حسب مكان العرض أو اجعلها Scrollable خارجيًا
            child: GridView.builder(
              itemCount: filteredDoctors.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (BuildContext context, int i) {
                final Doctor doc = filteredDoctors[i];
                return DoctorCard(
                  doctor: doc,
                  lastActiveText: _lastActiveText(doc.lastActive),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final String lastActiveText;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.lastActiveText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: <Widget>[
            CircleAvatar(
              radius: 32,
              backgroundImage: doctor.imageUrl != null
                  ? NetworkImage(doctor.imageUrl!)
                  : null,
              child: doctor.imageUrl == null
                  ? const Icon(Icons.person, size: 32, color: Colors.grey)
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              doctor.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              doctor.specialty,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              doctor.phone,
              style: TextStyle(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ...List.generate(
                  5,
                  (int star) => Icon(
                    star < doctor.rating.round()
                        ? Icons.star
                        : Icons.star_border,
                    color: Theme.of(context).colorScheme.secondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  doctor.rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              lastActiveText,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.tertiary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// Health News Section
class HealthNewsSection extends StatelessWidget {
  final bool isRtl;

  const HealthNewsSection({super.key, required this.isRtl});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          tr('health_news'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _newsDemoList(),
      ],
    );
  }

  Widget _newsCard(String image, String title, String desc) {
    return Builder(
      builder: (BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: Theme.of(context).colorScheme.primary, width: 2),
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                blurRadius: 8),
          ],
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, Object error,
                        StackTrace? stackTrace) =>
                    Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            Flexible(
              flex: 2,
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'اقرأ المزيد',
                  style: TextStyle(color: Colors.cyanAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _newsDemoList() {
    return Column(
      children: <Widget>[
        _newsCard(
          '',
          'فوائد المشي يومياً',
          'المشي يحسن الصحة العامة ويقلل من خطر الأمراض المزمنة.',
        ),
        _newsCard(
          '',
          'أهمية شرب الماء',
          'شرب الماء بانتظام يحافظ على وظائف الجسم ويزيد النشاط.',
        ),
      ],
    );
  }
}

// Health Suggestions Section
class HealthSuggestionsSection extends StatelessWidget {
  final bool isRtl;

  const HealthSuggestionsSection({super.key, required this.isRtl});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          isRtl ? 'اقتراحات صحية' : 'Health Suggestions',
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              _suggestionCard(Icons.tips_and_updates,
                  isRtl ? 'نصيحة اليوم' : 'Tip of the Day'),
              _suggestionCard(Icons.shield, isRtl ? 'وقاية' : 'Prevention'),
              _suggestionCard(
                  Icons.food_bank, isRtl ? 'غذاء صحي' : 'Healthy Food'),
              _suggestionCard(Icons.directions_run,
                  isRtl ? 'نشاط بدني' : 'Physical Activity'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _suggestionCard(IconData icon, String label) {
    return Container(
      width: 120,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.cyanAccent, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, color: Colors.cyanAccent, size: 28),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.cyanAccent, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'dart:ui' as ui; // 👈 علشان نستخدم TextDirection بتاع Flutter بس

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final isRtl = context.locale.languageCode == 'ar';
//     return Directionality(
//       textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           title: Row(
//             children: [
//               const Icon(Icons.health_and_safety, color: Colors.cyanAccent),
//               const SizedBox(width: 8),
//               Text(
//                 isRtl ? 'الصحة الذكية' : 'Smart Health',
//                 style: const TextStyle(color: Colors.cyanAccent),
//               ),
//             ],
//           ),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.notifications, color: Colors.white),
//               onPressed: () {},
//             ),
//           ],
//         ),
//         body: ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             Text(
//               isRtl ? 'مرحباً بك في تطبيق الصحة الذكية!' : 'Welcome to Smart Health!',
//               style: const TextStyle(
//                 color: Colors.cyanAccent,
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             QuickCardsSection(isRtl: isRtl),
//             const SizedBox(height: 24),
//             DoctorSection(),
//             const SizedBox(height: 24),
//             HealthNewsSection(isRtl: isRtl),
//             const SizedBox(height: 24),
//             HealthSuggestionsSection(isRtl: isRtl),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Quick Cards Section
// class QuickCardsSection extends StatelessWidget {
//   final bool isRtl;
//   const QuickCardsSection({required this.isRtl});
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 110,
//       child: ListView(
//         scrollDirection: Axis.horizontal,
//         children: [
//           _quickCard(Icons.smart_toy, isRtl ? 'المساعد الذكي' : 'AI Assistant'),
//           _quickCard(Icons.map, isRtl ? 'الخريطة' : 'Map'),
//           _quickCard(Icons.local_pharmacy, isRtl ? 'صيدلية' : 'Pharmacy'),
//           _quickCard(Icons.medical_services, isRtl ? 'أطباء' : 'Doctors'),
//           _quickCard(Icons.person, isRtl ? 'الملف الشخصي' : 'Profile'),
//         ],
//       ),
//     );
//   }
//   Widget _quickCard(IconData icon, String label) {
//     return Container(
//       width: 90,
//       margin: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: Colors.cyanAccent, width: 2),
//         boxShadow: [
//           BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 8),
//         ],
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, color: Colors.cyanAccent, size: 32),
//           const SizedBox(height: 8),
//           Text(
//             label,
//             style: const TextStyle(color: Colors.cyanAccent, fontSize: 13),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Health News Section
// class HealthNewsSection extends StatelessWidget {
//   final bool isRtl;
//   const HealthNewsSection({required this.isRtl});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           isRtl ? 'أخبار الصحة' : 'Health News',
//           style: const TextStyle(
//             color: Colors.cyanAccent,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 8),
//         _newsDemoList(),
//       ],
//     );
//   }
//   Widget _newsCard(String image, String title, String desc) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: Colors.cyanAccent, width: 2),
//         boxShadow: [
//           BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 8),
//         ],
//       ),
//       child: Row(
//         children: [
//           Flexible(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(18),
//               child: Image.asset(
//                 image,
//                 width: 80,
//                 height: 80,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) => Container(
//                   width: 80,
//                   height: 80,
//                   color: Colors.grey.shade800,
//                   Flexible(
//                     flex: 2,
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(18),
//                       child: Image.asset(
//                         image,
//                         width: 80,
//                         height: 80,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) => Container(
//                           width: 80,
//                           height: 80,
//                           color: Colors.grey.shade800,
//                           child: const Icon(
//                             Icons.image_not_supported,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Flexible(
//                     flex: 4,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           title,
//                           style: const TextStyle(
//                             color: Colors.cyanAccent,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(desc, style: const TextStyle(color: Colors.white70)),
//                       ],
//                     ),
//                   ),
//                   Flexible(
//                     flex: 2,
//                     child: TextButton(
//                       onPressed: () {},
//                       child: Text(
//                         'اقرأ المزيد',
//                         style: const TextStyle(color: Colors.cyanAccent),
//                       ),
//                     ),
//                   ),
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 8),
//         _newsDemoList(),
//       ],
//     );
//   }
//   Widget _newsDemoList() {
//     return Column(
//       children: [
//         _newsCard(
//           '',
//           'فوائد المشي يومياً',
//           'المشي يحسن الصحة العامة ويقلل من خطر الأمراض المزمنة.',
//         ),
//         _newsCard(
//           '',
//           'أهمية شرب الماء',
//           'شرب الماء بانتظام يحافظ على وظائف الجسم ويزيد النشاط.',
//         ),
//       ],
//     );
//   }
// }

// // Health Suggestions Section
// class HealthSuggestionsSection extends StatelessWidget {
//   final bool isRtl;
//   const HealthSuggestionsSection({required this.isRtl});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           isRtl ? 'اقتراحات صحية' : 'Health Suggestions',
//           style: const TextStyle(
//             color: Colors.cyanAccent,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 8),
//         SizedBox(
//           height: 90,
//           child: ListView(
//             scrollDirection: Axis.horizontal,
//             children: [
//               _suggestionCard(Icons.tips_and_updates, isRtl ? 'نصيحة اليوم' : 'Tip of the Day'),
//               _suggestionCard(Icons.shield, isRtl ? 'وقاية' : 'Prevention'),
//               _suggestionCard(Icons.food_bank, isRtl ? 'غذاء صحي' : 'Healthy Food'),
//               _suggestionCard(Icons.directions_run, isRtl ? 'نشاط بدني' : 'Physical Activity'),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//   Widget _suggestionCard(IconData icon, String label) {
//     return Container(
//       width: 120,
//       margin: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: Colors.cyanAccent, width: 2),
//         boxShadow: [
//           BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 8),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, color: Colors.cyanAccent, size: 28),
//           const SizedBox(width: 8),
//           Text(
//             label,
//             style: const TextStyle(color: Colors.cyanAccent, fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
//   final bool isRtl;
//   const HealthSuggestionsSection({required this.isRtl});
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           isRtl ? 'اقتراحات صحية' : 'Health Suggestions',
//           style: const TextStyle(
//             color: Colors.cyanAccent,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 8),
//         SizedBox(
//           height: 90,
//           child: ListView(
//             scrollDirection: Axis.horizontal,
//             children: [
//               _suggestionCard(Icons.tips_and_updates, isRtl ? 'نصيحة اليوم' : 'Tip of the Day'),
//               _suggestionCard(Icons.shield, isRtl ? 'وقاية' : 'Prevention'),
//               _suggestionCard(Icons.food_bank, isRtl ? 'غذاء صحي' : 'Healthy Food'),
//               _suggestionCard(Icons.directions_run, isRtl ? 'نشاط بدني' : 'Physical Activity'),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
// // نموذج الطبيب
// class Doctor {
//   final String name;
//   final String phone;
//   final String specialty;
//   final String? imageUrl;
//   final double rating;
//   final DateTime lastActive;
//   Doctor({required this.name, required this.phone, required this.specialty, this.imageUrl, required this.rating, required this.lastActive});
// }

// // بيانات أطباء وهمية
// final List<Doctor> fakeDoctors = List.generate(30, (i) {
//   final specialties = [
//     'Cardiologist', 'Dermatologist', 'Neurologist', 'Pediatrician', 'Dentist',
//     'Orthopedic', 'Psychiatrist', 'Ophthalmologist', 'Surgeon', 'Oncologist'
//   ];
//   return Doctor(
//     name: 'Dr. ${['Ahmed', 'Sara', 'Mohamed', 'Laila', 'Omar', 'Nour', 'Hassan', 'Mona', 'Youssef', 'Salma'][i % 10]} ${['Ali', 'Hassan', 'Saeed', 'Khaled', 'Fahmy', 'Tarek', 'Samir', 'Gamal', 'Farouk', 'Nabil'][i % 10]}',
//     phone: '+2010${(10000000 + i * 12345).toString().padLeft(8, '0')}',
//     specialty: specialties[i % specialties.length],
//     imageUrl: i % 3 == 0 ? null : 'https://randomuser.me/api/portraits/med/${i % 2 == 0 ? 'men' : 'women'}/${i % 100}.jpg',
//     rating: 3.0 + (i % 3) + (i % 5) * 0.2,
//     lastActive: DateTime.now().subtract(Duration(minutes: i * 17)),
//   );
// });

// // قسم الأطباء مع البحث والبطاقات
// class DoctorSection extends StatefulWidget {
//   @override
//   State<DoctorSection> createState() => _DoctorSectionState();
// }

// class _DoctorSectionState extends State<DoctorSection> {
//   String searchText = '';
//   List<Doctor> filteredDoctors = fakeDoctors;

//   void _filterDoctors(String text) {
//     setState(() {
//       searchText = text;
//       filteredDoctors = fakeDoctors.where((doc) {
//         final query = text.toLowerCase();
//         return doc.name.toLowerCase().contains(query) ||
//             doc.specialty.toLowerCase().contains(query) ||
//             doc.phone.contains(query);
//       }).toList();
//     });
//   }

//   String _lastActiveText(DateTime lastActive) {
//     final diff = DateTime.now().difference(lastActive);
//     if (diff.inMinutes < 60) {
//       return '${diff.inMinutes} min ago';
//     } else if (diff.inHours < 24) {
//       return '${diff.inHours} hours ago';
//     } else {
//       return '${diff.inDays} days ago';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('Find a Doctor', style: TextStyle(color: Colors.cyanAccent, fontSize: 20, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           TextField(
//             decoration: InputDecoration(
//               hintText: 'Search by name, specialty, or phone',
//               prefixIcon: const Icon(Icons.search),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               filled: true,
//               fillColor: Colors.white,
//             ),
//             onChanged: _filterDoctors,
//           ),
//           const SizedBox(height: 12),
//           Expanded(
//             child: GridView.builder(
//               itemCount: filteredDoctors.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 0.78,
//                 crossAxisSpacing: 12,
//                 mainAxisSpacing: 12,
//               ),
//               itemBuilder: (context, i) {
//                 final doc = filteredDoctors[i];
//                 return DoctorCard(doctor: doc, lastActiveText: _lastActiveText(doc.lastActive));
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class DoctorCard extends StatelessWidget {
//   final Doctor doctor;
//   final String lastActiveText;
//   const DoctorCard({super.key, required this.doctor, required this.lastActiveText});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           children: [
//             CircleAvatar(
//               radius: 32,
//               backgroundImage: doctor.imageUrl != null
//                   ? NetworkImage(doctor.imageUrl!)
//                   : null,
//               child: doctor.imageUrl == null
//                   ? const Icon(Icons.person, size: 32, color: Colors.grey)
//                   : null,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               doctor.name,
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             Text(
//               doctor.specialty,
//               style: TextStyle(color: Colors.cyan.shade700, fontSize: 14),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             Text(
//               doctor.phone,
//               style: const TextStyle(color: Colors.grey, fontSize: 13),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             const SizedBox(height: 6),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ...List.generate(5, (star) {
//                   return Icon(
//                     star < doctor.rating.round()
//                         ? Icons.star
//                         : Icons.star_border,
//                     color: Colors.amber,
//                     size: 18,
//                   );
//                 }),
//                 const SizedBox(width: 4),
//                 Text(
//                   doctor.rating.toStringAsFixed(1),
//                   style: const TextStyle(fontSize: 13),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(
//               lastActiveText,
//               style: const TextStyle(color: Colors.green, fontSize: 12),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// // ...existing code...
//           Flexible(
//             flex: 4,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     color: Colors.cyanAccent,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(desc, style: const TextStyle(color: Colors.white70)),
//               ],
//             ),
//           ),
//           Flexible(
//             flex: 2,
//             child: TextButton(
//               onPressed: () {},
//               child: Text(
//                 'اقرأ المزيد',
//                 style: const TextStyle(color: Colors.cyanAccent),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _suggestionCard(IconData icon, String label) {
//     return Container(
//       width: 120,
//       margin: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: Colors.cyanAccent, width: 2),
//         boxShadow: [
//           BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 8),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, color: Colors.cyanAccent, size: 28),
//           const SizedBox(width: 8),
//           Text(
//             label,
//             style: const TextStyle(color: Colors.cyanAccent, fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
// }
