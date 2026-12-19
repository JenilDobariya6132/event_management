// lib/config/api_config.dart

import 'package:flutter/foundation.dart';

class ApiConfig {
  // Base URL for PHP REST API
  // Automatically uses 'localhost' on Web & Desktop, '10.0.2.2' on Android Emulator
  // For physical devices, use your machine's IP address (e.g., 172.20.10.7)
  static String get host {
    if (kIsWeb) {
      return "localhost";
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Check if running on emulator
      // Note: This is a simple check, in a real app you might use device_info_plus
      return "10.0.2.2";
    }
    
    // For physical iOS/Android devices, use your machine's local IP
    // You can find this using 'ipconfig' (Windows) or 'ifconfig' (Mac/Linux)
    // CURRENT MACHINE IP: 172.20.10.7
    return "172.20.10.7"; 
  }

  // Production backend base, injected at build time, e.g.:
  //   flutter build appbundle --dart-define=API_BASE=https://yoursite.rf.gd/wedding_api/
  static const String _envBase = String.fromEnvironment('API_BASE');

  // Deployment base that both the API and admin panel live under.
  // Falls back to local dev (XAMPP) when no API_BASE is provided.
  static String get _deployBase {
    if (_envBase.isNotEmpty) {
      return _envBase.endsWith('/') ? _envBase : '$_envBase/';
    }
    return "http://$host/wedding_api/";
  }

  // If using XAMPP, this is usually "http://$host/wedding_api/api/"
  // If using 'php -S', this is usually "http://$host/api/"
  static String get baseUrl => "${_deployBase}api/";
  static String get adminUrl => "${_deployBase}admin/";

  // Payment Gateway Keys
  static const String razorpayKeyId = "rzp_test_wedding_key_12345";

  // API Endpoints
  static String get register => "${baseUrl}auth/register.php";
  static String get login => "${baseUrl}auth/login.php";
  static String get profile => "${baseUrl}auth/profile.php";
  static String get deleteAccount => "${baseUrl}auth/delete_account.php";
  
  static String get categories => "${baseUrl}categories/index.php";
  static String get vendors => "${baseUrl}vendors/index.php";
  static String get vendorDetails => "${baseUrl}vendors/details.php";
  static String get vendorManage => "${baseUrl}vendors/manage.php";
  static String get checkAvailability => "${baseUrl}vendors/check_availability.php";
  static String get destinations => "${baseUrl}destinations/index.php";

  static String get weddings => "${baseUrl}weddings/index.php";
  static String get budget => "${baseUrl}budget/index.php";
  static String get checklist => "${baseUrl}checklist/index.php";
  static String get guests => "${baseUrl}guests/index.php";
  static String get favorites => "${baseUrl}favorites/index.php";

  static String get bookings => "${baseUrl}bookings/index.php";
  static String get payments => "${baseUrl}payments/process.php";
  static String get reviews => "${baseUrl}reviews/index.php";
  static String get notifications => "${baseUrl}notifications/index.php";
  static String get banners => "${baseUrl}banners/index.php";

  // Custom Package APIs
  static String get createCustomPackage => "${baseUrl}custom_packages/create_custom_package.php";
  static String get updateCustomPackage => "${baseUrl}custom_packages/update_custom_package.php";
  static String get deleteCustomPackage => "${baseUrl}custom_packages/delete_custom_package.php";
  static String get getCustomPackages => "${baseUrl}custom_packages/get_custom_packages.php";
  static String get getCustomPackageDetails => "${baseUrl}custom_packages/get_custom_package_details.php";
  static String get addPackageService => "${baseUrl}custom_packages/add_package_service.php";
  static String get removePackageService => "${baseUrl}custom_packages/remove_package_service.php";
  static String get calculatePackageTotal => "${baseUrl}custom_packages/calculate_package_total.php";
  static String get requestPackageQuote => "${baseUrl}custom_packages/request_package_quote.php";
  static String get vendorPackageQuote => "${baseUrl}custom_packages/vendor_package_quote.php";
  static String get acceptPackageQuote => "${baseUrl}custom_packages/accept_package_quote.php";
  static String get rejectPackageQuote => "${baseUrl}custom_packages/reject_package_quote.php";
  static String get confirmCustomPackage => "${baseUrl}custom_packages/confirm_custom_package.php";

  // ── Vendor Module APIs ───────────────────────────────────────────────
  static String get vendorRegister => "${baseUrl}vendor/vendor_register.php";
  static String get vendorLogin    => "${baseUrl}vendor/vendor_login.php";
  static String get vendorProfile  => "${baseUrl}vendor/vendor_profile.php";
  static String get vendorServices => "${baseUrl}vendor/vendor_services.php";
  static String get vendorPackages => "${baseUrl}vendor/vendor_packages.php";
  static String get vendorBookings => "${baseUrl}vendor/vendor_bookings.php";
  static String get vendorBookingDetails => "${baseUrl}vendor/vendor_booking_details.php";
  static String get updateBookingStatus => "${baseUrl}vendor/update_booking_status.php";
  static String get vendorCustomRequests => "${baseUrl}vendor/vendor_custom_requests.php";
  static String get vendorQuotations   => "${baseUrl}vendor/vendor_quotations.php";
  static String get quotationResponse  => "${baseUrl}vendor/quotation_response.php";
  static String get vendorEarnings     => "${baseUrl}vendor/vendor_earnings.php";
  static String get vendorAvailability => "${baseUrl}vendor/vendor_availability.php";
  static String get vendorReviews      => "${baseUrl}vendor/vendor_reviews.php";
  static String get vendorOffers       => "${baseUrl}vendor/vendor_offers.php";
  static String get vendorMessages     => "${baseUrl}vendor/vendor_messages.php";
  static String get vendorStaff        => "${baseUrl}vendor/vendor_staff.php";
  static String get vendorReports      => "${baseUrl}vendor/vendor_reports.php";

  // ── Admin Module APIs ────────────────────────────────────────────────
  static String get adminLogin     => "${baseUrl}admin/admin_login.php";
  static String get adminDashboard => "${baseUrl}admin/dashboard.php";
  static String get adminVendors   => "${baseUrl}admin/vendors.php";
  static String get adminCustomers => "${baseUrl}admin/customers.php";
  static String get adminBookings  => "${baseUrl}admin/bookings.php";

  // Standard API Headers
  static Map<String, String> getHeaders([String? token]) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
