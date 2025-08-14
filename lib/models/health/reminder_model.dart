class ReminderModel {
  final String id;
  final String medicine;
  final String time;
  final String description;

  ReminderModel({
    required this.id,
    required this.medicine,
    required this.time,
    required this.description,
  });

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'] ?? '',
      medicine: map['medicine'] ?? '',
      time: map['time'] ?? '',
      description: map['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'medicine': medicine,
      'time': time,
      'description': description,
    };
  }
}
