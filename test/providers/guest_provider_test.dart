// test/providers/guest_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/providers/guest_provider.dart';
import 'package:event/models/guest_model.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('GuestProvider', () {
    late GuestProvider provider;

    setUp(() {
      provider = GuestProvider();
    });

    group('initial state', () {
      test('guests list starts empty', () {
        expect(provider.guests, isEmpty);
      });

      test('stats map starts empty', () {
        expect(provider.stats, isEmpty);
      });

      test('isLoading starts false', () {
        expect(provider.isLoading, isFalse);
      });

      test('totalHeadcount is 0 initially', () {
        expect(provider.totalHeadcount, 0);
      });

      test('attendingHeadcount is 0 initially', () {
        expect(provider.attendingHeadcount, 0);
      });

      test('vegCount is 0 initially', () {
        expect(provider.vegCount, 0);
      });

      test('accommodationCount is 0 initially', () {
        expect(provider.accommodationCount, 0);
      });
    });

    group('fetchGuests (demo fallback)', () {
      test('fetchGuests populates guests with demo data when API unavailable', () async {
        await provider.fetchGuests();
        expect(provider.guests, isNotEmpty);
        expect(provider.isLoading, isFalse);
      });

      test('demo guests list has 4 guests', () async {
        await provider.fetchGuests();
        expect(provider.guests.length, 4);
      });

      test('guests are GuestModel instances', () async {
        await provider.fetchGuests();
        for (final g in provider.guests) {
          expect(g, isA<GuestModel>());
        }
      });

      test('totalHeadcount is sum of all member counts', () async {
        await provider.fetchGuests();
        final expected = provider.guests.fold(0, (sum, g) => sum + g.memberCount);
        expect(provider.totalHeadcount, expected);
      });

      test('attendingHeadcount counts only attending guests', () async {
        await provider.fetchGuests();
        final expected = provider.guests
            .where((g) => g.rsvpStatus == 'attending')
            .fold(0, (sum, g) => sum + g.memberCount);
        expect(provider.attendingHeadcount, expected);
      });

      test('vegCount counts only veg guests', () async {
        await provider.fetchGuests();
        final expected = provider.guests
            .where((g) => g.foodPreference == 'veg')
            .fold(0, (sum, g) => sum + g.memberCount);
        expect(provider.vegCount, expected);
      });

      test('accommodationCount counts guests needing accommodation', () async {
        await provider.fetchGuests();
        final expected = provider.guests
            .where((g) => g.accommodationNeeded)
            .fold(0, (sum, g) => sum + g.memberCount);
        expect(provider.accommodationCount, expected);
      });

      test('guests have valid side values', () async {
        await provider.fetchGuests();
        const validSides = {'bride', 'groom'};
        for (final g in provider.guests) {
          expect(validSides.contains(g.side), isTrue,
              reason: '"${g.side}" is not a valid side');
        }
      });

      test('guests have valid rsvpStatus values', () async {
        await provider.fetchGuests();
        const validStatuses = {'attending', 'declined', 'pending'};
        for (final g in provider.guests) {
          expect(validStatuses.contains(g.rsvpStatus), isTrue,
              reason: '"${g.rsvpStatus}" is not a valid rsvpStatus');
        }
      });

      test('guests have valid foodPreference values', () async {
        await provider.fetchGuests();
        const validPreferences = {'veg', 'non_veg', 'jain'};
        for (final g in provider.guests) {
          expect(validPreferences.contains(g.foodPreference), isTrue,
              reason: '"${g.foodPreference}" is not a valid foodPreference');
        }
      });

      test('guests have positive memberCount', () async {
        await provider.fetchGuests();
        for (final g in provider.guests) {
          expect(g.memberCount, greaterThan(0));
        }
      });

      test('fetchGuests with filters does not throw', () async {
        await provider.fetchGuests(side: 'bride', rsvpStatus: 'attending');
        expect(provider.isLoading, isFalse);
      });

      test('fetchGuests with search does not throw', () async {
        await provider.fetchGuests(search: 'Sharma');
        expect(provider.isLoading, isFalse);
      });
    });
  });
}
