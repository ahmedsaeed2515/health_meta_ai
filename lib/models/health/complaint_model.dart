class ComplaintModel {
  final String id;
  final String userId;
  final String message;
  final String? status;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.message,
    this.status,
  });

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      message: map['message'] ?? '',
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'message': message,
      'status': status
    };
  }
}
