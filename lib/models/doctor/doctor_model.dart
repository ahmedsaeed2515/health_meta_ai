import 'package:flutter/foundation.dart';

@immutable
class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String phone;
  final double rating; // 0.0 - 5.0
  final String location; // clinic/location text
  final int experienceYears;
  final String imageUrl;
  final String description;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    required this.rating,
    required this.location,
    required this.experienceYears,
    required this.imageUrl,
    required this.description,
  });
}
