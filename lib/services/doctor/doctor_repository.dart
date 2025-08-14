import 'package:health_meta/models/doctor/doctor_model.dart';

class DoctorRepository {
  const DoctorRepository();

  List<DoctorModel> listDoctors() {
    return _dummyDoctors;
  }
}

final List<DoctorModel> _dummyDoctors = <DoctorModel>[
  const DoctorModel(
    id: 'doc_1',
    name: 'Dr. Ahmed Ali',
    specialty: 'Cardiologist',
    phone: '+201011111111',
    rating: 4.6,
    location: 'Cairo, Nasr City',
    experienceYears: 12,
    imageUrl: 'https://randomuser.me/api/portraits/men/11.jpg',
    description:
        'Specialist in heart diseases with over 12 years of experience.',
  ),
  const DoctorModel(
    id: 'doc_2',
    name: 'Dr. Sara Hassan',
    specialty: 'Dermatologist',
    phone: '+201022222222',
    rating: 4.8,
    location: 'Giza, Dokki',
    experienceYears: 9,
    imageUrl: 'https://randomuser.me/api/portraits/women/12.jpg',
    description: 'Expert in skin care and cosmetic dermatology.',
  ),
  const DoctorModel(
    id: 'doc_3',
    name: 'Dr. Mohamed Saeed',
    specialty: 'Neurologist',
    phone: '+201033333333',
    rating: 4.5,
    location: 'Alexandria, Smouha',
    experienceYears: 15,
    imageUrl: 'https://randomuser.me/api/portraits/men/13.jpg',
    description: 'Diagnosis and treatment of neurological disorders.',
  ),
  const DoctorModel(
    id: 'doc_4',
    name: 'Dr. Laila Omar',
    specialty: 'Pediatrician',
    phone: '+201044444444',
    rating: 4.7,
    location: 'Cairo, Maadi',
    experienceYears: 10,
    imageUrl: 'https://randomuser.me/api/portraits/women/14.jpg',
    description: 'Child health and nutrition specialist.',
  ),
  const DoctorModel(
    id: 'doc_5',
    name: 'Dr. Omar Nabil',
    specialty: 'Dentist',
    phone: '+201055555555',
    rating: 4.4,
    location: 'Giza, 6th of October',
    experienceYears: 7,
    imageUrl: 'https://randomuser.me/api/portraits/men/15.jpg',
    description: 'Cosmetic and restorative dentistry.',
  ),
];
