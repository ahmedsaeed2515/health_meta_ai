class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? phone;
  final String? photoUrl;
  final String? age;
  final String? height;
  final String? weight;
  final String? gender;
  final String accountType; // 'guest' or 'registered'

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.phone,
    this.photoUrl,
    this.age,
    this.height,
    this.weight,
    this.gender,
    this.accountType = 'guest',
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> map) {
    return UserProfile(
      uid: id,
      email: map['email'] ?? '',
      displayName: map['displayName'],
      phone: map['phone'],
      photoUrl: map['photoUrl'],
      age: map['age'],
      height: map['height'],
      weight: map['weight'],
      gender: map['gender'],
      accountType: map['accountType'] ?? 'guest',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'photoUrl': photoUrl,
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      'accountType': accountType,
      'updatedAt': DateTime.now(),
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? phone,
    String? photoUrl,
    String? age,
    String? height,
    String? weight,
    String? gender,
    String? accountType,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      accountType: accountType ?? this.accountType,
    );
  }

  bool get isGuest => accountType == 'guest';
  bool get isRegistered => accountType == 'registered';
}
