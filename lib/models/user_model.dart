class UserModel {
  final String userId;
  final String name;
  final String email;
  final String profileImage;

  const UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.profileImage,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      userId: (data['userId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      profileImage: (data['profileImage'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'profileImage': profileImage,
    };
  }
}
