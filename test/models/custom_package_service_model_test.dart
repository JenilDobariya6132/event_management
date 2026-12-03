// test/models/custom_package_service_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/custom_package_service_model.dart';

void main() {
  group('CustomPackageServiceModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'package_id': 10,
          'category_id': 2,
          'category_name': 'Photography',
          'vendor_id': 5,
          'vendor_name': 'PixelPerfect Studio',
          'service_id': 3,
          'vendor_package_id': 7,
          'service_name': 'Gold Package',
          'package_option_name': 'Gold',
          'quantity': '2',
          'unit_price': '40000',
          'additional_price': '5000',
          'total_price': '85000',
          'price_per_plate': null,
          'options': {'hours': 8, 'albums': 2},
          'notes': 'Drone included',
          'status': 'Active',
          'vendor_rating': '4.9',
          'vendor_image': 'https://example.com/studio.jpg',
          'vendor_city': 'Udaipur',
        };

    group('fromJson', () {
      test('parses complete service JSON', () {
        final s = CustomPackageServiceModel.fromJson(sampleJson());
        expect(s.id, 1);
        expect(s.packageId, 10);
        expect(s.categoryId, 2);
        expect(s.categoryName, 'Photography');
        expect(s.vendorId, 5);
        expect(s.vendorName, 'PixelPerfect Studio');
        expect(s.serviceId, 3);
        expect(s.vendorPackageId, 7);
        expect(s.serviceName, 'Gold Package');
        expect(s.packageOptionName, 'Gold');
        expect(s.quantity, 2);
        expect(s.unitPrice, 40000.0);
        expect(s.additionalPrice, 5000.0);
        expect(s.totalPrice, 85000.0);
        expect(s.pricePerPlate, isNull);
        expect(s.options['hours'], 8);
        expect(s.options['albums'], 2);
        expect(s.notes, 'Drone included');
        expect(s.status, 'Active');
        expect(s.vendorRating, 4.9);
        expect(s.vendorImage, 'https://example.com/studio.jpg');
        expect(s.vendorCity, 'Udaipur');
      });

      test('defaults quantity to 1 when missing', () {
        final json = sampleJson()..remove('quantity');
        final s = CustomPackageServiceModel.fromJson(json);
        expect(s.quantity, 1);
      });

      test('defaults status to Active when missing', () {
        final json = sampleJson()..remove('status');
        final s = CustomPackageServiceModel.fromJson(json);
        expect(s.status, 'Active');
      });

      test('handles null optional ids', () {
        final json = sampleJson()
          ..['category_id'] = null
          ..['vendor_id'] = null
          ..['service_id'] = null
          ..['vendor_package_id'] = null;
        final s = CustomPackageServiceModel.fromJson(json);
        expect(s.categoryId, isNull);
        expect(s.vendorId, isNull);
        expect(s.serviceId, isNull);
        expect(s.vendorPackageId, isNull);
      });

      test('parses options_json string fallback', () {
        final json = sampleJson()
          ..remove('options')
          ..['options'] = null
          ..['options_json'] = '{"drone": true, "hours": 6}';
        final s = CustomPackageServiceModel.fromJson(json);
        expect(s.options['drone'], true);
        expect(s.options['hours'], 6);
      });

      test('parses price_per_plate when present', () {
        final json = sampleJson()..['price_per_plate'] = '850';
        final s = CustomPackageServiceModel.fromJson(json);
        expect(s.pricePerPlate, 850.0);
      });
    });

    group('toJson', () {
      test('serialises service to JSON', () {
        final s = CustomPackageServiceModel.fromJson(sampleJson());
        final json = s.toJson();
        expect(json['id'], 1);
        expect(json['package_id'], 10);
        expect(json['category_name'], 'Photography');
        expect(json['vendor_name'], 'PixelPerfect Studio');
        expect(json['quantity'], 2);
        expect(json['total_price'], 85000.0);
        expect(json['status'], 'Active');
      });
    });

    group('copyWith', () {
      test('updates quantity and totalPrice', () {
        final s = CustomPackageServiceModel.fromJson(sampleJson());
        final updated = s.copyWith(quantity: 3, totalPrice: 120000.0);
        expect(updated.quantity, 3);
        expect(updated.totalPrice, 120000.0);
        // Original unchanged
        expect(s.quantity, 2);
        expect(s.totalPrice, 85000.0);
      });

      test('preserves unchanged fields', () {
        final s = CustomPackageServiceModel.fromJson(sampleJson());
        final updated = s.copyWith(quantity: 1);
        expect(updated.categoryName, s.categoryName);
        expect(updated.vendorName, s.vendorName);
        expect(updated.unitPrice, s.unitPrice);
      });
    });
  });
}
