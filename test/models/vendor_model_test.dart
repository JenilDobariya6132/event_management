// test/models/vendor_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/vendor_model.dart';

void main() {
  group('VendorModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'user_id': 10,
          'business_name': 'Grand Palace Events',
          'category_id': 2,
          'category_name': 'Venues & Resorts',
          'city': 'Udaipur',
          'address': 'Lake Pichola Shore, Udaipur',
          'starting_price': '150000',
          'description': 'Luxury wedding destination',
          'rating': '4.9',
          'total_reviews': '320',
          'status': 'active',
          'profile_image': 'https://example.com/vendor.jpg',
        };

    group('fromJson', () {
      test('parses complete vendor JSON', () {
        final v = VendorModel.fromJson(sampleJson());
        expect(v.id, 1);
        expect(v.userId, 10);
        expect(v.businessName, 'Grand Palace Events');
        expect(v.categoryId, 2);
        expect(v.categoryName, 'Venues & Resorts');
        expect(v.city, 'Udaipur');
        expect(v.address, 'Lake Pichola Shore, Udaipur');
        expect(v.startingPrice, 150000.0);
        expect(v.description, 'Luxury wedding destination');
        expect(v.rating, 4.9);
        expect(v.totalReviews, 320);
        expect(v.status, 'active');
        expect(v.profileImage, 'https://example.com/vendor.jpg');
      });

      test('handles integer starting_price', () {
        final json = sampleJson()..['starting_price'] = 200000;
        final v = VendorModel.fromJson(json);
        expect(v.startingPrice, 200000.0);
      });

      test('defaults rating to 0 when null', () {
        final json = sampleJson()..['rating'] = null;
        final v = VendorModel.fromJson(json);
        expect(v.rating, 0.0);
      });

      test('defaults totalReviews to 0 when null', () {
        final json = sampleJson()..['total_reviews'] = null;
        final v = VendorModel.fromJson(json);
        expect(v.totalReviews, 0);
      });

      test('defaults status to pending when missing', () {
        final json = sampleJson()..remove('status');
        final v = VendorModel.fromJson(json);
        expect(v.status, 'pending');
      });

      test('handles string ids', () {
        final json = sampleJson()
          ..['id'] = '5'
          ..['user_id'] = '15'
          ..['category_id'] = '3';
        final v = VendorModel.fromJson(json);
        expect(v.id, 5);
        expect(v.userId, 15);
        expect(v.categoryId, 3);
      });

      test('handles null optional fields', () {
        final json = sampleJson()
          ..['address'] = null
          ..['description'] = null
          ..['profile_image'] = null
          ..['category_name'] = null;
        final v = VendorModel.fromJson(json);
        expect(v.address, isNull);
        expect(v.description, isNull);
        expect(v.profileImage, isNull);
        expect(v.categoryName, isNull);
      });
    });

    group('VendorModel constructor', () {
      test('creates valid vendor with required fields', () {
        final v = VendorModel(
          id: 1,
          userId: 10,
          businessName: 'Test Vendor',
          categoryId: 1,
          city: 'Mumbai',
          startingPrice: 50000.0,
          rating: 4.5,
          totalReviews: 100,
          status: 'active',
        );
        expect(v.id, 1);
        expect(v.businessName, 'Test Vendor');
        expect(v.startingPrice, 50000.0);
        expect(v.rating, 4.5);
        expect(v.totalReviews, 100);
      });
    });
  });
}
