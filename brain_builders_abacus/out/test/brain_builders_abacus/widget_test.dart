import 'package:flutter_test/flutter_test.dart';
import 'package:brain_builders_abacus/models/user.dart';

void main() {
  group('UserModel Tests', () {
    test('should parse user model from JSON successfully', () {
      final json = {
        'id': 1,
        'full_name': 'Arjun Sharma',
        'email': 'student@brainbuilders.com',
        'phone': '+918888888888',
        'level': 'Abacus Level 2',
        'role': 'student',
      };

      final user = UserModel.fromJson(json);

      expect(user.id, 1);
      expect(user.fullName, 'Arjun Sharma');
      expect(user.email, 'student@brainbuilders.com');
      expect(user.phone, '+918888888888');
      expect(user.level, 'Abacus Level 2');
      expect(user.role, 'student');
    });

    test('should convert user model to JSON successfully', () {
      final user = UserModel(
        id: 2,
        fullName: 'Admin User',
        email: 'admin@brainbuilders.com',
        phone: '+919999999999',
        level: 'Master',
        role: 'admin',
      );

      final json = user.toJson();

      expect(json['id'], 2);
      expect(json['full_name'], 'Admin User');
      expect(json['email'], 'admin@brainbuilders.com');
      expect(json['phone'], '+919999999999');
      expect(json['level'], 'Master');
      expect(json['role'], 'admin');
    });
  });
}
