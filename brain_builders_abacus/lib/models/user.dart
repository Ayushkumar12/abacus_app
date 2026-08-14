class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String level;
  final String role;
  final String status;
  final String? profileImage;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.level,
    required this.role,
    this.status = 'approved',
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      level: json['level'] ?? '',
      role: json['role'] ?? 'student',
      status: json['status'] ?? 'approved',
      profileImage: json['profile_image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'level': level,
      'role': role,
      'status': status,
      'profile_image': profileImage,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? level,
    String? role,
    String? status,
    String? profileImage,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      level: level ?? this.level,
      role: role ?? this.role,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}
