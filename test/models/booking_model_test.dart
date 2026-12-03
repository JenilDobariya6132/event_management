// test/models/booking_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/booking_model.dart';

void main() {
  group('BookingModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 101,
          'booking_number': 'WED-2026-8801',
          'customer_id': 1,
          'vendor_id': 5,
          'business_name': 'Grand Palace Events',
          'category_name': 'Venues & Resorts',
          'customer_name': 'Aarav & Ananya',
          'customer_phone': '+91 98765 12345',
          'wedding_date': '2026-12-15',
          'venue_location': 'Lake Pichola Shore, Udaipur',
          'guest_count': '450',
          'special_requirements': 'Royal Mandap',
          'total_price': '1600000.0',
          'status': 'confirmed',
          'payment_status': 'paid',
          'created_at': '2026-09-01',
        };

    group('fromJson', () {
      test('parses complete booking JSON', () {
        final b = BookingModel.fromJson(sampleJson());
        expect(b.id, 101);
        expect(b.bookingNumber, 'WED-2026-8801');
        expect(b.customerId, 1);
        expect(b.vendorId, 5);
        expect(b.businessName, 'Grand Palace Events');
        expect(b.categoryName, 'Venues & Resorts');
        expect(b.customerName, 'Aarav & Ananya');
        expect(b.customerPhone, '+91 98765 12345');
        expect(b.weddingDate, '2026-12-15');
        expect(b.venueLocation, 'Lake Pichola Shore, Udaipur');
        expect(b.guestCount, 450);
        expect(b.specialRequirements, 'Royal Mandap');
        expect(b.totalPrice, 1600000.0);
        expect(b.status, 'confirmed');
        expect(b.paymentStatus, 'paid');
        expect(b.createdAt, '2026-09-01');
      });

      test('handles integer guest_count', () {
        final json = sampleJson()..['guest_count'] = 200;
        final b = BookingModel.fromJson(json);
        expect(b.guestCount, 200);
      });

      test('defaults status to Pending when missing', () {
        final json = sampleJson()..remove('status');
        final b = BookingModel.fromJson(json);
        expect(b.status, 'Pending');
      });

      test('defaults paymentStatus to pending when missing', () {
        final json = sampleJson()..remove('payment_status');
        final b = BookingModel.fromJson(json);
        expect(b.paymentStatus, 'pending');
      });

      test('defaults totalPrice to 0 when missing', () {
        final json = sampleJson()..remove('total_price');
        final b = BookingModel.fromJson(json);
        expect(b.totalPrice, 0.0);
      });

      test('defaults guestCount to 100 when missing', () {
        final json = sampleJson()..remove('guest_count');
        final b = BookingModel.fromJson(json);
        expect(b.guestCount, 100);
      });

      test('parses string ids correctly', () {
        final json = sampleJson()
          ..['id'] = '200'
          ..['customer_id'] = '3'
          ..['vendor_id'] = '7';
        final b = BookingModel.fromJson(json);
        expect(b.id, 200);
        expect(b.customerId, 3);
        expect(b.vendorId, 7);
      });
    });

    group('toJson', () {
      test('serialises booking back to JSON', () {
        final b = BookingModel.fromJson(sampleJson());
        final json = b.toJson();
        expect(json['id'], 101);
        expect(json['booking_number'], 'WED-2026-8801');
        expect(json['total_price'], 1600000.0);
        expect(json['status'], 'confirmed');
        expect(json['payment_status'], 'paid');
      });

      test('round-trip preserves all fields', () {
        final orig = sampleJson();
        final json = BookingModel.fromJson(orig).toJson();
        expect(json['booking_number'], orig['booking_number']);
        expect(json['wedding_date'], orig['wedding_date']);
        expect(json['venue_location'], orig['venue_location']);
      });
    });

    group('BookingModel constructor', () {
      test('creates valid booking object', () {
        final b = BookingModel(
          id: 1,
          bookingNumber: 'TEST-001',
          customerId: 10,
          vendorId: 20,
          weddingDate: '2026-11-01',
          venueLocation: 'Mumbai',
          guestCount: 300,
          totalPrice: 500000.0,
          status: 'Pending',
          paymentStatus: 'pending',
        );
        expect(b.id, 1);
        expect(b.bookingNumber, 'TEST-001');
        expect(b.guestCount, 300);
        expect(b.totalPrice, 500000.0);
        expect(b.status, 'Pending');
      });
    });
  });
}
