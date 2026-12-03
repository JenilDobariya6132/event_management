// test/providers/booking_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/providers/booking_provider.dart';
import 'package:event/models/booking_model.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('BookingProvider', () {
    late BookingProvider provider;

    setUp(() {
      provider = BookingProvider();
    });

    group('initial state', () {
      test('bookings list starts empty', () {
        expect(provider.bookings, isEmpty);
      });

      test('selectedBooking starts null', () {
        expect(provider.selectedBooking, isNull);
      });

      test('isLoading starts false', () {
        expect(provider.isLoading, isFalse);
      });
    });

    group('fetchBookings (demo fallback)', () {
      test('fetchBookings populates bookings with demo data when API unavailable', () async {
        await provider.fetchBookings();
        expect(provider.bookings, isNotEmpty);
        expect(provider.isLoading, isFalse);
      });

      test('fetched bookings have valid IDs', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b.id, greaterThan(0));
        }
      });

      test('fetched bookings have non-empty booking numbers', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b.bookingNumber, isNotEmpty);
        }
      });

      test('fetched bookings have positive totalPrice', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b.totalPrice, greaterThan(0));
        }
      });

      test('fetchBookings with status filter does not throw', () async {
        await provider.fetchBookings(status: 'confirmed');
        expect(provider.isLoading, isFalse);
      });

      test('fetchBookings with All status does not filter', () async {
        await provider.fetchBookings(status: 'All');
        expect(provider.isLoading, isFalse);
      });
    });

    group('BookingModel integration', () {
      test('bookings list contains BookingModel instances', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b, isA<BookingModel>());
        }
      });

      test('demo bookings have valid weddingDate format', () async {
        await provider.fetchBookings();
        final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
        for (final b in provider.bookings) {
          expect(dateRegex.hasMatch(b.weddingDate), isTrue,
              reason: 'weddingDate "${b.weddingDate}" should match YYYY-MM-DD');
        }
      });

      test('demo bookings have non-empty venueLocation', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b.venueLocation, isNotEmpty);
        }
      });

      test('demo bookings have positive guestCount', () async {
        await provider.fetchBookings();
        for (final b in provider.bookings) {
          expect(b.guestCount, greaterThan(0));
        }
      });

      test('demo bookings have valid paymentStatus values', () async {
        await provider.fetchBookings();
        const validStatuses = {'paid', 'partial', 'pending', 'refunded'};
        for (final b in provider.bookings) {
          expect(validStatuses.contains(b.paymentStatus), isTrue,
              reason: '"${b.paymentStatus}" is not a valid paymentStatus');
        }
      });
    });

    group('createBooking (local fallback)', () {
      test('createBooking returns a Map result', () async {
        // First fetch demo bookings
        await provider.fetchBookings();
        final result = await provider.createBooking(
          vendorId: 1,
          weddingDate: '2026-12-20',
          venueLocation: 'Jaipur, Rajasthan',
          guestCount: 200,
          specialRequirements: 'Mandap setup',
          totalPrice: 150000.0,
        );
        expect(result, isA<Map<String, dynamic>>());
      });
    });
  });
}
