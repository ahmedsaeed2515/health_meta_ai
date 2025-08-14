import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/health/news_model.dart';

class FirestoreService {
  Stream<List<NewsModel>> getNewsStream() {
    return FirebaseFirestore.instance
        .collection('news')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
            final Map<String, dynamic> data = doc.data();
            return NewsModel(
              id: doc.id,
              title: data['title'] ?? '',
              description: data['description'] ?? '',
              imageUrl: data['imageUrl'] ?? '',
              date: (data['date'] as Timestamp).toDate(),
            );
          }).toList(),
        );
  }

  Stream<List<SuggestionModel>> getSuggestionsStream() {
    return FirebaseFirestore.instance.collection('suggestions').snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
            final Map<String, dynamic> data = doc.data();
            return SuggestionModel(
              id: doc.id,
              title: data['title'] ?? '',
              description: data['description'] ?? '',
              iconUrl: data['iconUrl'] ?? '',
            );
          }).toList(),
        );
  }
}

class SuggestionModel {
  final String id;
  final String title;
  final String description;
  final String iconUrl;

  SuggestionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconUrl,
  });
}
