// test/models/guest_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/models/guest_model.dart';

void main() {
  group('GuestModel', () {
    Map<String, dynamic> sampleJson() => {
          'id': 1,
          'wedding_id': 10,
          'guest_name': 'Ravi Kumar',
          'phone': '+91 9876543210',
          'family_tag': 'Sharma Family',
          'side': 'bride',
          'member_count': '3',
          'invitation_status': 'invited',
          'rsvp_status': 'attending',
          'food_preference': 'veg',
          'accommodation_needed': '1',
        };

    group('fromJson', () {
      test('parses complete guest JSON', () {
        final g = GuestModel.fromJson(sampleJson());
        expect(g.id, 1);
        expect(g.weddingId, 10);
        expect(g.guestName, 'Ravi Kumar');
        expect(g.phone, '+91 9876543210');
        expect(g.familyTag, 'Sharma Family');
        expect(g.side, 'bride');
        expect(g.memberCount, 3);
        expect(g.invitationStatus, 'invited');
        expect(g.rsvpStatus, 'attending');
        expect(g.foodPreference, 'veg');
        expect(g.accommodationNeeded, isTrue);
      });

      test('accommodation_needed = "0" is false', () {
        final json = sampleJson()..['accommodation_needed'] = '0';
        final g = GuestModel.fromJson(json);
        expect(g.accommodationNeeded, isFalse);
      });

      test('accommodation_needed = true (bool) is true', () {
        final json = sampleJson()..['accommodation_needed'] = true;
        final g = GuestModel.fromJson(json);
        expect(g.accommodationNeeded, isTrue);
      });

      test('accommodation_needed = false (bool) is false', () {
        final json = sampleJson()..['accommodation_needed'] = false;
        final g = GuestModel.fromJson(json);
        expect(g.accommodationNeeded, isFalse);
      });

      test('defaults familyTag to Family when missing', () {
        final json = sampleJson()..remove('family_tag');
        final g = GuestModel.fromJson(json);
        expect(g.familyTag, 'Family');
      });

      test('defaults side to bride when missing', () {
        final json = sampleJson()..remove('side');
        final g = GuestModel.fromJson(json);
        expect(g.side, 'bride');
      });

      test('defaults memberCount to 1 when null', () {
        final json = sampleJson()..['member_count'] = null;
        final g = GuestModel.fromJson(json);
        expect(g.memberCount, 1);
      });

      test('defaults rsvpStatus to pending when missing', () {
        final json = sampleJson()..remove('rsvp_status');
        final g = GuestModel.fromJson(json);
        expect(g.rsvpStatus, 'pending');
      });

      test('defaults foodPreference to veg when missing', () {
        final json = sampleJson()..remove('food_preference');
        final g = GuestModel.fromJson(json);
        expect(g.foodPreference, 'veg');
      });

      test('handles string ids', () {
        final json = sampleJson()
          ..['id'] = '5'
          ..['wedding_id'] = '20';
        final g = GuestModel.fromJson(json);
        expect(g.id, 5);
        expect(g.weddingId, 20);
      });

      test('handles null phone', () {
        final json = sampleJson()..['phone'] = null;
        final g = GuestModel.fromJson(json);
        expect(g.phone, isNull);
      });
    });
  });
}
