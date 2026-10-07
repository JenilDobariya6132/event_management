// lib/services/vendor_api_service.dart
// Centralized service layer for all vendor-side API calls

import '../config/api_config.dart';
import 'api_service.dart';

class VendorApiService {
  // ── Auth ──────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> registerVendor(Map<String, dynamic> data) =>
      ApiService.post(ApiConfig.vendorRegister, data);

  static Future<Map<String, dynamic>> loginVendor(String email, String password) =>
      ApiService.post(ApiConfig.vendorLogin, {'email': email, 'password': password});

  // ── Profile ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() =>
      ApiService.get(ApiConfig.vendorProfile);

  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) =>
      ApiService.post(ApiConfig.vendorProfile, data);

  // ── Services ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getServices() =>
      ApiService.get(ApiConfig.vendorServices);

  static Future<Map<String, dynamic>> addService(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorServices}?action=add', data);

  static Future<Map<String, dynamic>> updateService(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorServices}?action=update', data);

  static Future<Map<String, dynamic>> deleteService(int serviceId) =>
      ApiService.post('${ApiConfig.vendorServices}?action=delete', {'service_id': serviceId});

  static Future<Map<String, dynamic>> toggleService(int serviceId) =>
      ApiService.post('${ApiConfig.vendorServices}?action=toggle', {'service_id': serviceId});

  // ── Packages ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getPackages() =>
      ApiService.get(ApiConfig.vendorPackages);

  static Future<Map<String, dynamic>> addPackage(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorPackages}?action=add', data);

  static Future<Map<String, dynamic>> updatePackage(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorPackages}?action=update', data);

  static Future<Map<String, dynamic>> deletePackage(int packageId) =>
      ApiService.post('${ApiConfig.vendorPackages}?action=delete', {'package_id': packageId});

  // ── Bookings ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getBookings({String? status}) =>
      ApiService.get('${ApiConfig.vendorBookings}${status != null ? "?status=$status" : ""}');

  static Future<Map<String, dynamic>> getBookingDetails(int bookingId) =>
      ApiService.get('${ApiConfig.vendorBookings}?action=details&booking_id=$bookingId');

  static Future<Map<String, dynamic>> updateBookingStatus(
      int bookingId, String status, {String? notes, String? cancelReason}) =>
      ApiService.post('${ApiConfig.vendorBookings}?action=update_status', {
        'booking_id': bookingId,
        'status': status,
        if (notes != null) 'notes': notes,
        if (cancelReason != null) 'cancellation_reason': cancelReason,
      });

  // ── Custom Package Requests ───────────────────────────────────────
  static Future<Map<String, dynamic>> getCustomRequests({String? status}) =>
      ApiService.get('${ApiConfig.vendorCustomRequests}${status != null ? "?status=$status" : ""}');

  static Future<Map<String, dynamic>> getCustomRequestDetails(int serviceId) =>
      ApiService.get('${ApiConfig.vendorCustomRequests}?action=details&service_id=$serviceId');

  static Future<Map<String, dynamic>> claimCustomRequest(int serviceId) =>
      ApiService.post('${ApiConfig.vendorCustomRequests}?action=claim', {'service_id': serviceId});

  // ── Quotations ────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getQuotations({String? status}) =>
      ApiService.get('${ApiConfig.vendorQuotations}${status != null ? "?status=$status" : ""}');

  static Future<Map<String, dynamic>> getQuotationDetails(int quotationId) =>
      ApiService.get('${ApiConfig.vendorQuotations}?action=details&quotation_id=$quotationId');

  static Future<Map<String, dynamic>> createQuotation(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorQuotations}?action=create', data);

  static Future<Map<String, dynamic>> updateQuotation(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorQuotations}?action=update', data);

  static Future<Map<String, dynamic>> sendQuotation(int quotationId) =>
      ApiService.post('${ApiConfig.vendorQuotations}?action=send', {'quotation_id': quotationId});

  static Future<Map<String, dynamic>> withdrawQuotation(int quotationId) =>
      ApiService.post('${ApiConfig.vendorQuotations}?action=withdraw', {'quotation_id': quotationId});

  // ── Earnings ──────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getEarnings({String period = 'all'}) =>
      ApiService.get('${ApiConfig.vendorEarnings}?period=$period');

  // ── Availability ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getAvailability(String month) =>
      ApiService.get('${ApiConfig.vendorAvailability}?month=$month');

  static Future<Map<String, dynamic>> setAvailability(
      String date, bool isAvailable, {String? notes}) =>
      ApiService.post(ApiConfig.vendorAvailability, {
        'action': 'set',
        'date': date,
        'is_available': isAvailable ? 1 : 0,
        if (notes != null) 'notes': notes,
      });

  static Future<Map<String, dynamic>> bulkSetAvailability(
      List<String> dates, bool isAvailable, {String? notes}) =>
      ApiService.post(ApiConfig.vendorAvailability, {
        'action': 'bulk',
        'dates': dates,
        'is_available': isAvailable ? 1 : 0,
        if (notes != null) 'notes': notes,
      });

  // ── Gallery ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> uploadGalleryImage(
      String imageUrl, {String caption = 'Portfolio Image'}) =>
      ApiService.post('${ApiConfig.vendorManage}?action=add_image', {
        'image_url': imageUrl,
        'caption': caption,
      });

  // ── Reviews ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getReviews() =>
      ApiService.get(ApiConfig.vendorReviews);

  static Future<Map<String, dynamic>> replyToReview(int reviewId, String reply) =>
      ApiService.post(ApiConfig.vendorReviews, {'review_id': reviewId, 'reply': reply});

  // ── Offers ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getOffers() =>
      ApiService.get(ApiConfig.vendorOffers);

  static Future<Map<String, dynamic>> addOffer(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorOffers}?action=add', data);

  static Future<Map<String, dynamic>> toggleOffer(int offerId) =>
      ApiService.post('${ApiConfig.vendorOffers}?action=toggle', {'offer_id': offerId});

  static Future<Map<String, dynamic>> deleteOffer(int offerId) =>
      ApiService.post('${ApiConfig.vendorOffers}?action=delete', {'offer_id': offerId});

  // ── Staff ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getStaff() =>
      ApiService.get(ApiConfig.vendorStaff);

  static Future<Map<String, dynamic>> addStaff(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorStaff}?action=add', data);

  static Future<Map<String, dynamic>> updateStaff(Map<String, dynamic> data) =>
      ApiService.post('${ApiConfig.vendorStaff}?action=update', data);

  static Future<Map<String, dynamic>> deleteStaff(int staffId) =>
      ApiService.post('${ApiConfig.vendorStaff}?action=delete', {'staff_id': staffId});

  // ── Messages / Chat ───────────────────────────────────────────────
  static Future<Map<String, dynamic>> getConversations() =>
      ApiService.get(ApiConfig.vendorMessages);

  static Future<Map<String, dynamic>> getMessages(int customerId, int vendorId) =>
      ApiService.get('${ApiConfig.vendorMessages}?customer_id=$customerId&vendor_id=$vendorId');

  static Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> data) =>
      ApiService.post(ApiConfig.vendorMessages, data);

  // ── Reports ───────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getReports() =>
      ApiService.get(ApiConfig.vendorReports);

  // ── Notifications ─────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getNotifications() =>
      ApiService.get(ApiConfig.notifications);
}
