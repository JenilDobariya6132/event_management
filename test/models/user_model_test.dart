// test/models/user_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/user_model.dart';

void main() {
  group('UserModel', () {
    group('fromJson', () {
      test('parses a complete customer JSON', () {
        final json = {
          'id': 1,
          'full_name': 'Aarav Sharma',
          'email': 'aarav@example.com',
          'phone': '+91 98765 12345',
          'role': 'customer',
          'profile_image': 'https://example.com/pic.jpg',
          'vendor_id': null,
        };
        final user = UserModel.fromJson(json);
        expect(user.id, 1);
        expect(user.fullName, 'Aarav Sharma');
        expect(user.email, 'aarav@example.com');
        expect(user.phone, '+91 98765 12345');
        expect(user.role, 'customer');
        expect(user.profileImage, 'https://example.com/pic.jpg');
        expect(user.vendorId, isNull);
      });

      test('parses vendor JSON with string ids', () {
        final json = {
          'id': '2',
          'full_name': 'Royal Palace Events',
          'email': 'palace@vendor.com',
          'phone': null,
          'role': 'vendor',
          'profile_image': null,
          'vendor_id': '5',
        };
        final user = UserModel.fromJson(json);
        expect(user.id, 2);
        expect(user.role, 'vendor');
        expect(user.vendorId, 5);
      });

      test('defaults role to customer when missing', () {
        final json = {'id': 3, 'full_name': 'Test', 'email': 'test@test.com'};
        final user = UserModel.fromJson(json);
        expect(user.role, 'customer');
      });

      test('handles string id correctly', () {
        final json = {'id': '10', 'full_name': 'X', 'email': 'x@x.com', 'role': 'customer'};
        final user = UserModel.fromJson(json);
        expect(user.id, 10);
      });
    });

    group('toJson', () {
      test('serialises all fields correctly', () {
        final user = UserModel(
          id: 1,
          fullName: 'Aarav Sharma',
          email: 'aarav@example.com',
          phone: '+91 98765 12345',
          role: 'customer',
          profileImage: 'https://example.com/pic.jpg',
          vendorId: null,
        );
        final json = user.toJson();
        expect(json['id'], 1);
        expect(json['full_name'], 'Aarav Sharma');
        expect(json['email'], 'aarav@example.com');
        expect(json['phone'], '+91 98765 12345');
        expect(json['role'], 'customer');
        expect(json['profile_image'], 'https://example.com/pic.jpg');
        expect(json['vendor_id'], isNull);
      });

      test('round-trip preserves data', () {
        final original = {
          'id': 7,
          'full_name': 'Round Trip',
          'email': 'rt@test.com',
          'phone': '9999999999',
          'role': 'vendor',
          'profile_image': null,
          'vendor_id': 3,
        };
        final json = UserModel.fromJson(original).toJson();
        expect(json['id'], original['id']);
        expect(json['full_name'], original['full_name']);
        expect(json['vendor_id'], original['vendor_id']);
      });
    });
  });
}
