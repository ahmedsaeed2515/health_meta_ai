class UserModel {
  final String uid;
  final String email;
  final String? age;
  final String? height;
  final String? weight;
  final String? gender;
  final String? phone;

  UserModel({
    required this.uid,
    required this.email,
    this.age,
    this.height,
    this.weight,
    this.gender,
    this.phone,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      age: map['age'],
      height: map['height'],
      weight: map['weight'],
      gender: map['gender'],
      phone: map['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'email': email,
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      'phone': phone,
    };
  }
}
