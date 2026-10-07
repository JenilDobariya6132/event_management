// lib/services/custom_package_service.dart

import '../config/api_config.dart';
import '../services/api_service.dart';

class CustomPackageService {
  // ─── Package CRUD ───────────────────────────────────────────

  static Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.createCustomPackage, data);
  }

  static Future<Map<String, dynamic>> updatePackage(Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.updateCustomPackage, data);
  }

  static Future<Map<String, dynamic>> deletePackage(int packageId) async {
    return await ApiService.post(
      ApiConfig.deleteCustomPackage,
      {'package_id': packageId},
    );
  }

  static Future<Map<String, dynamic>> getPackages({String? status}) async {
    String url = ApiConfig.getCustomPackages;
    if (status != null && status.isNotEmpty) url += '?status=$status';
    return await ApiService.get(url);
  }

  static Future<Map<String, dynamic>> getPackageDetails(int packageId) async {
    return await ApiService.get('${ApiConfig.getCustomPackageDetails}?id=$packageId');
  }

  // ─── Services ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> addService(Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.addPackageService, data);
  }

  static Future<Map<String, dynamic>> removeService(int serviceId) async {
    return await ApiService.post(
      ApiConfig.removePackageService,
      {'service_id': serviceId},
    );
  }

  // ─── Price Calculation ───────────────────────────────────────

  static Future<Map<String, dynamic>> calculateTotal(int packageId) async {
    return await ApiService.post(
      ApiConfig.calculatePackageTotal,
      {'package_id': packageId},
    );
  }

  // ─── Quotes ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> requestQuote(int packageId, {String? notes}) async {
    return await ApiService.post(ApiConfig.requestPackageQuote, {
      'package_id': packageId,
      if (notes != null) 'notes': notes,
    });
  }

  static Future<Map<String, dynamic>> vendorRespondToQuote(Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.vendorPackageQuote, data);
  }

  static Future<Map<String, dynamic>> acceptQuote(int quoteId) async {
    return await ApiService.post(ApiConfig.acceptPackageQuote, {'quote_id': quoteId});
  }

  static Future<Map<String, dynamic>> rejectQuote(int quoteId, {String? reason}) async {
    return await ApiService.post(ApiConfig.rejectPackageQuote, {
      'quote_id': quoteId,
      if (reason != null) 'reason': reason,
    });
  }

  // ─── Confirm / Book ─────────────────────────────────────────

  static Future<Map<String, dynamic>> confirmPackage(int packageId) async {
    return await ApiService.post(
      ApiConfig.confirmCustomPackage,
      {'package_id': packageId},
    );
  }
}
