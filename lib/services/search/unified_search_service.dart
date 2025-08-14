import 'package:health_meta/models/doctor/doctor_model.dart';
import 'package:health_meta/services/doctor/doctor_repository.dart';

class SearchResultItem {
  final String id;
  final String title;
  final String subtitle;
  final String type; // doctor | facility | tip
  SearchResultItem(
      {required this.id,
      required this.title,
      required this.subtitle,
      required this.type});
}

class UnifiedSearchService {
  UnifiedSearchService({DoctorRepository? doctorRepository})
      : _doctorRepository = doctorRepository ?? const DoctorRepository();

  final DoctorRepository _doctorRepository;

  Future<List<SearchResultItem>> searchAll(String query) async {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return <SearchResultItem>[];

    final List<SearchResultItem> results = <SearchResultItem>[];

    // Doctors
    final List<DoctorModel> doctors = _doctorRepository.listDoctors();
    for (final DoctorModel d in doctors) {
      if (d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.phone.contains(query)) {
        results.add(SearchResultItem(
            id: d.id, title: d.name, subtitle: d.specialty, type: 'doctor'));
      }
    }

    // TODO: Facilities & Tips integration when sources are ready

    return results;
  }
}
