import 'package:cloud_firestore/cloud_firestore.dart';

class FacilityModel {
  final String id;
  final String name;
  final String type; // pharmacy, hospital, clinic, radiology, outpatient
  final GeoPoint location;
  final String? address;
  final String? phone;
  final String? openHours;
  final String? photoUrl;

  FacilityModel({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    this.address,
    this.phone,
    this.openHours,
    this.photoUrl,
  });

  factory FacilityModel.fromMap(String id, Map<String, dynamic> data) {
    return FacilityModel(
      id: id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'pharmacy',
      location: data['location'] as GeoPoint,
      address: data['address'],
      phone: data['phone'],
      openHours: data['openHours'],
      photoUrl: data['photoUrl'],
    );
  }
}
