import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/health/tip_model.dart';

class TipsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<TipModel>> fetchTipsOrFallback() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _db
          .collection('tips')
          .orderBy('updatedAt', descending: true)
          .limit(12)
          .get();
      if (snapshot.docs.isEmpty) return _fallback();
      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              TipModel.fromMap(d.id, d.data()))
          .toList();
    } catch (_) {
      return _fallback();
    }
  }

  List<TipModel> _fallback() {
    return <TipModel>[
      TipModel(
          id: '1',
          title: 'Tip of the Day',
          description: 'Drink enough water throughout the day.'),
      TipModel(
          id: '2',
          title: 'Healthy Food',
          description: 'Add fruits and vegetables to every meal.'),
      TipModel(
          id: '3',
          title: 'Physical Activity',
          description: 'Walk 20–30 minutes daily.'),
    ];
  }
}
