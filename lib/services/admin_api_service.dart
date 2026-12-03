// lib/services/admin_api_service.dart
// Centralized service layer for all admin-side API calls.
// Admin calls pass an explicit token because the admin session is kept
// separately from the customer/vendor session.

import '../config/api_config.dart';
import 'api_service.dart';

class AdminApiService {
  static Future<Map<String, dynamic>> login(String email, String password) =>
      ApiService.post(ApiConfig.adminLogin, {'email': email, 'password': password});

  static Future<Map<String, dynamic>> getDashboard(String token) =>
      ApiService.get(ApiConfig.adminDashboard, token: token);

  static Future<Map<String, dynamic>> getVendors(String token, {String? status}) =>
      ApiService.get(
        '${ApiConfig.adminVendors}${status != null && status.isNotEmpty ? "?status=$status" : ""}',
        token: token,
      );

  static Future<Map<String, dynamic>> updateVendorStatus(
          String token, int vendorId, String action) =>
      ApiService.post(
        ApiConfig.adminVendors,
        {'vendor_id': vendorId, 'action': action},
        token: token,
      );

  static Future<Map<String, dynamic>> getCustomers(String token) =>
      ApiService.get(ApiConfig.adminCustomers, token: token);

  static Future<Map<String, dynamic>> getBookings(String token) =>
      ApiService.get(ApiConfig.adminBookings, token: token);
}
