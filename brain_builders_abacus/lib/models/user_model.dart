class UserAdminModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String level;
  final String role;
  final String status;
  final String createdAt;

  UserAdminModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.level,
    required this.role,
    this.status = 'approved',
    required this.createdAt,
  });

  factory UserAdminModel.fromJson(Map<String, dynamic> json) {
    return UserAdminModel(
      id: json['id'] as int,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      level: json['level'] as String? ?? 'All Levels',
      role: json['role'] as String? ?? 'student',
      status: json['status'] as String? ?? 'approved',
      createdAt: json['created_at'] as String? ?? '',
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
      'created_at': createdAt,
    };
  }
}
