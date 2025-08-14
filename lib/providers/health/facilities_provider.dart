import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/health/facility_model.dart';
import '../../services/geo_service.dart';

class FacilitiesProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GeoService _geo = GeoService();

  String selectedType = 'pharmacy';
  List<FacilityModel> facilities = <FacilityModel>[];
  bool isLoading = false;

  static const bool firebaseDisabled = true; // اجعلها false لإعادة التفعيل

  void setType(String type) {
    selectedType = type;
    notifyListeners();
  }

  Future<void> fetchFacilities() async {
    isLoading = true;
    notifyListeners();
    if (firebaseDisabled) {
      facilities = <FacilityModel>[]; // بيانات وهمية أو فارغة
      isLoading = false;
      notifyListeners();
      return;
    }
    try {
      final QuerySnapshot<Map<String, dynamic>> s = await _db
          .collection('facilities')
          .where('type', isEqualTo: selectedType)
          .limit(200)
          .get();
      facilities = s.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              FacilityModel.fromMap(d.id, d.data()))
          .toList();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  FacilityModel? findNearest({required double lat, required double lng}) {
    double minD = double.infinity;
    FacilityModel? nearest;
    for (final FacilityModel f in facilities) {
      final double d =
          _geo.distanceKm(lat, lng, f.location.latitude, f.location.longitude);
      if (d < minD) {
        minD = d;
        nearest = f;
      }
    }
    return nearest;
  }
}
