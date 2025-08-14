class UserModel {
  final String phone;
  final String displayName;
  UserModel({required this.phone, required this.displayName});

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        phone: map['phone'],
        displayName: map['displayName'] ?? '',
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'phone': phone,
        'displayName': displayName,
      };
}
