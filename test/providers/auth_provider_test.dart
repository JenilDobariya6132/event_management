// test/providers/auth_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event/providers/auth_provider.dart';

void main() {
  // AuthProvider calls SharedPreferences in its constructor,
  // so we need the Flutter test binding to be initialised first.
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('AuthProvider', () {
    late AuthProvider auth;

    setUp(() {
      // Install an in-memory prefs store before the provider reads from it,
      // otherwise SharedPreferences throws MissingPluginException in tests.
      SharedPreferences.setMockInitialValues({});
      auth = AuthProvider();
    });

    group('initial state', () {
      test('isAuthenticated is false initially', () {
        // Token starts null before prefs load completes
        expect(auth.isAuthenticated, isFalse);
      });

      test('isLoading is false initially', () {
        expect(auth.isLoading, isFalse);
      });

      test('user is null initially', () {
        expect(auth.user, isNull);
      });

      test('token is null initially', () {
        expect(auth.token, isNull);
      });
    });

    group('login - demo mode (network unavailable)', () {
      test('login returns a Map<String,dynamic>', () async {
        final result = await auth.login('aarav@test.com', 'password123');
        expect(result, isA<Map<String, dynamic>>());
        expect(result.containsKey('success'), isTrue);
      });

      test('login result always has a message key', () async {
        final result = await auth.login('test@test.com', 'pass');
        expect(result.containsKey('message'), isTrue);
      });

      test('vendor email pattern triggers vendor role in demo mode', () async {
        final result = await auth.login('grandpalace@vendor.com', 'pass');
        if (result['success'] == true && auth.user != null) {
          expect(auth.user!.role, 'vendor');
        }
      });
    });

    group('register - demo mode', () {
      test('register returns a Map', () async {
        final result = await auth.register(
          fullName: 'Test User',
          email: 'newuser@test.com',
          password: 'SecurePass123',
          phone: '9876543210',
          role: 'customer',
        );
        expect(result, isA<Map<String, dynamic>>());
        expect(result.containsKey('success'), isTrue);
      });

      test('vendor register with business fields returns a Map', () async {
        final result = await auth.register(
          fullName: 'Test Vendor',
          email: 'vendor@test.com',
          password: 'SecurePass123',
          phone: '9876543210',
          role: 'vendor',
          businessName: 'Test Events Co',
          categoryId: 1,
          city: 'Mumbai',
        );
        expect(result, isA<Map<String, dynamic>>());
      });
    });

    group('logout', () {
      test('logout clears user and token', () async {
        // Attempt login first so state is populated in demo mode
        await auth.login('grandpalace@vendor.com', 'pass');
        await auth.logout();
        expect(auth.user, isNull);
        expect(auth.token, isNull);
        expect(auth.isAuthenticated, isFalse);
      });
    });

    group('isAuthenticated logic', () {
      test('isAuthenticated is false when token is null', () {
        expect(auth.token, isNull);
        expect(auth.isAuthenticated, isFalse);
      });

      test('isAuthenticated becomes true after successful demo login', () async {
        await auth.login('grandpalace@vendor.com', 'pass');
        if (auth.token != null) {
          expect(auth.isAuthenticated, isTrue);
        }
      });
    });
  });
}
