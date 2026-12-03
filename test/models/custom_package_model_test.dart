// test/models/custom_package_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/custom_package_model.dart';

void main() {
  group('CustomPackageModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'package_uid': 'PKG-2026-001',
          'user_id': 5,
          'package_name': 'Royal Wedding Package',
          'wedding_id': null,
          'bride_name': 'Ananya',
          'groom_name': 'Aarav',
          'wedding_date': '2026-12-15',
          'wedding_location': 'Udaipur',
          'guest_count': '450',
          'wedding_type': 'Full Wedding',
          'wedding_style': 'Royal Traditional',
          'budget': '3000000',
          'subtotal': '2500000',
          'discount': '50000',
          'tax': '225000',
          'additional_charges': '25000',
          'grand_total': '2700000',
          'status': 'Draft',
          'special_requirements': 'Royal Mandap',
          'notes': null,
          'created_at': '2026-09-01',
          'updated_at': '2026-09-05',
          'services': [],
          'quotes': [],
          'service_count': '3',
          'quote_count': '0',
          'budget_used_percent': '90',
          'is_over_budget': false,
          'customer_name': 'Aarav Sharma',
          'customer_email': 'aarav@example.com',
          'customer_phone': '+91 98765 12345',
        };

    group('fromJson', () {
      test('parses complete custom package JSON', () {
        final pkg = CustomPackageModel.fromJson(sampleJson());
        expect(pkg.id, 1);
        expect(pkg.packageUid, 'PKG-2026-001');
        expect(pkg.userId, 5);
        expect(pkg.packageName, 'Royal Wedding Package');
        expect(pkg.weddingId, isNull);
        expect(pkg.brideName, 'Ananya');
        expect(pkg.groomName, 'Aarav');
        expect(pkg.weddingDate, '2026-12-15');
        expect(pkg.weddingLocation, 'Udaipur');
        expect(pkg.guestCount, 450);
        expect(pkg.budget, 3000000.0);
        expect(pkg.subtotal, 2500000.0);
        expect(pkg.discount, 50000.0);
        expect(pkg.tax, 225000.0);
        expect(pkg.additionalCharges, 25000.0);
        expect(pkg.grandTotal, 2700000.0);
        expect(pkg.status, 'Draft');
        expect(pkg.serviceCount, 3);
        expect(pkg.quoteCount, 0);
        expect(pkg.budgetUsedPercent, 90.0);
        expect(pkg.isOverBudget, isFalse);
        expect(pkg.customerName, 'Aarav Sharma');
      });

      test('is_over_budget = true works', () {
        final json = sampleJson()..['is_over_budget'] = true;
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isOverBudget, isTrue);
      });

      test('is_over_budget = 1 (integer) works', () {
        final json = sampleJson()..['is_over_budget'] = 1;
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isOverBudget, isTrue);
      });

      test('defaults status to Draft when missing', () {
        final json = sampleJson()..remove('status');
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.status, 'Draft');
      });

      test('parses nested services list', () {
        final json = sampleJson()
          ..['services'] = [
            {
              'id': 1,
              'package_id': 1,
              'category_id': null,
              'category_name': 'Photography',
              'vendor_id': 5,
              'vendor_name': 'PixelPerfect',
              'service_id': null,
              'vendor_package_id': null,
              'service_name': 'Gold Package',
              'package_option_name': null,
              'quantity': '1',
              'unit_price': '80000',
              'additional_price': '0',
              'total_price': '80000',
              'price_per_plate': null,
              'options': {},
              'notes': null,
              'status': 'Active',
              'vendor_rating': '4.8',
              'vendor_image': null,
              'vendor_city': 'Udaipur',
            }
          ];
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.services.length, 1);
        expect(pkg.services[0].categoryName, 'Photography');
        expect(pkg.services[0].vendorName, 'PixelPerfect');
        expect(pkg.services[0].totalPrice, 80000.0);
      });
    });

    group('status getters', () {
      test('isDraft returns true for Draft status', () {
        final pkg = CustomPackageModel.fromJson(sampleJson());
        expect(pkg.isDraft, isTrue);
        expect(pkg.isSubmitted, isFalse);
        expect(pkg.isQuoteRequested, isFalse);
        expect(pkg.isConfirmed, isFalse);
        expect(pkg.isCancelled, isFalse);
      });

      test('isConfirmed returns true for Confirmed status', () {
        final json = sampleJson()..['status'] = 'Confirmed';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isDraft, isFalse);
        expect(pkg.isConfirmed, isTrue);
      });

      test('isSubmitted returns true for Submitted status', () {
        final json = sampleJson()..['status'] = 'Submitted';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isSubmitted, isTrue);
      });

      test('isQuoteRequested returns true for Quote Requested status', () {
        final json = sampleJson()..['status'] = 'Quote Requested';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isQuoteRequested, isTrue);
      });

      test('isCancelled returns true for Cancelled status', () {
        final json = sampleJson()..['status'] = 'Cancelled';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.isCancelled, isTrue);
      });
    });

    group('remainingBudget', () {
      test('returns budget minus grandTotal when under budget', () {
        final pkg = CustomPackageModel.fromJson(sampleJson());
        // budget=3000000, grandTotal=2700000
        expect(pkg.remainingBudget, 300000.0);
      });

      test('is negative when over budget', () {
        final json = sampleJson()
          ..['budget'] = '1000000'
          ..['grand_total'] = '1200000';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.remainingBudget, -200000.0);
      });

      test('is zero when at exact budget', () {
        final json = sampleJson()
          ..['budget'] = '2700000'
          ..['grand_total'] = '2700000';
        final pkg = CustomPackageModel.fromJson(json);
        expect(pkg.remainingBudget, 0.0);
      });
    });
  });
}
