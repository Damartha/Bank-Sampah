class UserModel {
  final int id;
  final String name;
  final String email;
  final String? password;
  final String? profilePicture;
  final String? phoneNumber;
  final String? address;
  final String role;
  final int emailVerified;
  final String? createdAt;
  final String? updatedAt;
  final dynamic profile; // bisa diubah sesuai struktur profile sebenarnya
  final int point;
  final dynamic membership; 
  final String? token;

  UserModel({
    required this.id,
    this.name = '',
    this.email = '',
    this.password,
    this.profilePicture,
    this.phoneNumber,
    this.address,
    this.role = 'user',
    this.emailVerified = 0,
    this.createdAt,
    this.updatedAt,
    this.profile,
    this.point = 0,
    this.membership,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString(),
      profilePicture: json['profile_picture']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      address: json['address']?.toString(),
      role: json['role']?.toString() ?? 'user',
      emailVerified: json['email_verified'] is int
          ? json['email_verified']
          : int.tryParse(json['email_verified']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      profile: json['profile'],
      point: json['point'] is int ? json['point'] : int.tryParse(json['point']?.toString() ?? '0') ?? 0,
      membership: json['membership'],
      token: json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'profile_picture': profilePicture,
      'phone_number': phoneNumber,
      'address': address,
      'role': role,
      'email_verified': emailVerified,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'profile': profile,
      'point': point,
      'membership': membership,
      'token': token,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? profilePicture,
    String? phoneNumber,
    String? address,
    String? role,
    int? emailVerified,
    String? createdAt,
    String? updatedAt,
    dynamic profile,
    int? point,
    dynamic membership,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      profilePicture: profilePicture ?? this.profilePicture,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      role: role ?? this.role,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profile: profile ?? this.profile,
      point: point ?? this.point,
      membership: membership ?? this.membership,
      token: token ?? this.token,
    );
  }
}
