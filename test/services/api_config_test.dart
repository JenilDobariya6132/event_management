// test/services/api_config_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:event/config/api_config.dart';

void main() {
  group('ApiConfig', () {
    group('URL construction', () {
      test('baseUrl ends with a slash', () {
        expect(ApiConfig.baseUrl.endsWith('/'), isTrue);
      });

      test('adminUrl ends with a slash', () {
        expect(ApiConfig.adminUrl.endsWith('/'), isTrue);
      });

      test('baseUrl contains the api path segment', () {
        expect(ApiConfig.baseUrl, contains('/wedding_api/api/'));
      });

      test('adminUrl contains the admin path segment', () {
        expect(ApiConfig.adminUrl, contains('/wedding_api/admin/'));
      });

      test('login URL contains auth/login.php', () {
        expect(ApiConfig.login, endsWith('auth/login.php'));
      });

      test('register URL contains auth/register.php', () {
        expect(ApiConfig.register, endsWith('auth/register.php'));
      });

      test('profile URL contains auth/profile.php', () {
        expect(ApiConfig.profile, endsWith('auth/profile.php'));
      });

      test('categories URL contains categories/index.php', () {
        expect(ApiConfig.categories, endsWith('categories/index.php'));
      });

      test('vendors URL contains vendors/index.php', () {
        expect(ApiConfig.vendors, endsWith('vendors/index.php'));
      });

      test('destinations URL contains destinations/index.php', () {
        expect(ApiConfig.destinations, endsWith('destinations/index.php'));
      });

      test('bookings URL contains bookings/index.php', () {
        expect(ApiConfig.bookings, endsWith('bookings/index.php'));
      });

      test('payments URL contains payments/process.php', () {
        expect(ApiConfig.payments, endsWith('payments/process.php'));
      });

      test('reviews URL contains reviews/index.php', () {
        expect(ApiConfig.reviews, endsWith('reviews/index.php'));
      });

      test('notifications URL contains notifications/index.php', () {
        expect(ApiConfig.notifications, endsWith('notifications/index.php'));
      });

      test('banners URL contains banners/index.php', () {
        expect(ApiConfig.banners, endsWith('banners/index.php'));
      });
    });

    group('custom package URLs', () {
      test('createCustomPackage URL is correct', () {
        expect(ApiConfig.createCustomPackage,
            endsWith('custom_packages/create_custom_package.php'));
      });

      test('getCustomPackages URL is correct', () {
        expect(ApiConfig.getCustomPackages,
            endsWith('custom_packages/get_custom_packages.php'));
      });

      test('requestPackageQuote URL is correct', () {
        expect(ApiConfig.requestPackageQuote,
            endsWith('custom_packages/request_package_quote.php'));
      });

      test('rejectPackageQuote URL is correct', () {
        expect(ApiConfig.rejectPackageQuote,
            endsWith('custom_packages/reject_package_quote.php'));
      });

      test('acceptPackageQuote URL is correct', () {
        expect(ApiConfig.acceptPackageQuote,
            endsWith('custom_packages/accept_package_quote.php'));
      });

      test('confirmCustomPackage URL is correct', () {
        expect(ApiConfig.confirmCustomPackage,
            endsWith('custom_packages/confirm_custom_package.php'));
      });
    });

    group('vendor module URLs', () {
      test('vendorRegister URL is correct', () {
        expect(ApiConfig.vendorRegister, endsWith('vendor/vendor_register.php'));
      });

      test('vendorLogin URL is correct', () {
        expect(ApiConfig.vendorLogin, endsWith('vendor/vendor_login.php'));
      });

      test('vendorProfile URL is correct', () {
        expect(ApiConfig.vendorProfile, endsWith('vendor/vendor_profile.php'));
      });

      test('vendorBookings URL is correct', () {
        expect(ApiConfig.vendorBookings, endsWith('vendor/vendor_bookings.php'));
      });

      test('vendorEarnings URL is correct', () {
        expect(ApiConfig.vendorEarnings, endsWith('vendor/vendor_earnings.php'));
      });

      test('vendorReports URL is correct', () {
        expect(ApiConfig.vendorReports, endsWith('vendor/vendor_reports.php'));
      });
    });

    group('getHeaders', () {
      test('returns Content-Type and Accept without token', () {
        final headers = ApiConfig.getHeaders();
        expect(headers['Content-Type'], 'application/json');
        expect(headers['Accept'], 'application/json');
        expect(headers.containsKey('Authorization'), isFalse);
      });

      test('returns Content-Type, Accept, and Authorization with token', () {
        final headers = ApiConfig.getHeaders('my_token_123');
        expect(headers['Content-Type'], 'application/json');
        expect(headers['Accept'], 'application/json');
        expect(headers['Authorization'], 'Bearer my_token_123');
      });

      test('does not include Authorization for empty token', () {
        final headers = ApiConfig.getHeaders('');
        expect(headers.containsKey('Authorization'), isFalse);
      });

      test('does not include Authorization for null token', () {
        final headers = ApiConfig.getHeaders(null);
        expect(headers.containsKey('Authorization'), isFalse);
      });

      test('Authorization header uses Bearer scheme', () {
        final headers = ApiConfig.getHeaders('abc123');
        expect(headers['Authorization']!.startsWith('Bearer '), isTrue);
      });
    });

    group('URL uniqueness', () {
      test('all endpoint URLs are distinct', () {
        final urls = [
          ApiConfig.login,
          ApiConfig.register,
          ApiConfig.profile,
          ApiConfig.categories,
          ApiConfig.vendors,
          ApiConfig.destinations,
          ApiConfig.weddings,
          ApiConfig.budget,
          ApiConfig.checklist,
          ApiConfig.guests,
          ApiConfig.bookings,
          ApiConfig.payments,
          ApiConfig.reviews,
          ApiConfig.notifications,
          ApiConfig.banners,
        ];
        final uniqueUrls = urls.toSet();
        expect(uniqueUrls.length, urls.length,
            reason: 'All endpoint URLs should be distinct');
      });
    });
  });
}
