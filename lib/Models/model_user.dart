class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String role;
  final String? profilePicture;
  final int currentPoints;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.address,
    required this.role,
    this.profilePicture,
    this.currentPoints = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phone_number'] as String?,
      address: json['address'] as String?,
      role: json['role'] as String,
      profilePicture: json['profile_picture'] as String?,
      currentPoints: json['point'] ?? 0, // FIX disini
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "phone_number": phoneNumber,
      "address": address,
      "role": role,
      "profile_picture": profilePicture,
      "point": currentPoints,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? address,
    String? role,
    String? profilePicture,
    int? currentPoints,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      role: role ?? this.role,
      profilePicture: profilePicture ?? this.profilePicture,
      currentPoints: currentPoints ?? this.currentPoints,
    );
  }
}


class AuthResponse {
  final UserModel user;
  final String token;

  AuthResponse({required this.user, required this.token});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: UserModel.fromJson(json['user']),
      token: json['token'],
    );
  }
}
