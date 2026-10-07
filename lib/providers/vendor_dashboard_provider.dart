// lib/providers/vendor_dashboard_provider.dart

import 'package:flutter/material.dart';
import '../models/vendor_service_model.dart';
import '../models/vendor_package_model.dart';
import '../models/quotation_model.dart';
import '../models/custom_package_request_model.dart';
import '../models/availability_model.dart';
import '../models/message_model.dart';
import '../models/vendor_offer_model.dart';
import '../models/vendor_staff_model.dart';
import '../models/review_model.dart';
import '../models/booking_model.dart';
import '../services/vendor_api_service.dart';

class VendorDashboardProvider with ChangeNotifier {
  // ── State ─────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _error;

  // Profile
  Map<String, dynamic>? _vendorProfile;
  Map<String, dynamic>? _dashboardStats;
  List<String> _portfolio = [];

  // Business data
  List<VendorServiceModel> _services = [];
  List<VendorPackageModel> _packages = [];
  List<BookingModel> _bookings = [];
  List<QuotationModel> _quotations = [];
  List<CustomPackageRequestModel> _customRequests = [];
  List<AvailabilityModel> _availability = [];
  List<BookedDateModel> _bookedDates = [];
  List<VendorOfferModel> _offers = [];
  List<VendorStaffModel> _staff = [];
  List<ConversationModel> _conversations = [];
  List<MessageModel> _activeConversation = [];
  List<ReviewModel> _reviews = [];
  Map<String, dynamic>? _ratingDistribution;

  // Earnings
  Map<String, dynamic>? _earningsStats;
  List<Map<String, dynamic>> _monthlyRevenue = [];
  List<Map<String, dynamic>> _transactions = [];

  // Reports
  Map<String, dynamic>? _reports;

  // ── Getters ───────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get vendorProfile => _vendorProfile;
  Map<String, dynamic>? get dashboardStats => _dashboardStats;
  List<String> get portfolio => _portfolio;
  List<VendorServiceModel> get services => _services;
  List<VendorPackageModel> get packages => _packages;
  List<BookingModel> get bookings => _bookings;
  List<QuotationModel> get quotations => _quotations;
  List<CustomPackageRequestModel> get customRequests => _customRequests;
  List<AvailabilityModel> get availability => _availability;
  List<BookedDateModel> get bookedDates => _bookedDates;
  List<VendorOfferModel> get offers => _offers;
  List<VendorStaffModel> get staff => _staff;
  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get activeConversation => _activeConversation;
  List<ReviewModel> get reviews => _reviews;
  Map<String, dynamic>? get ratingDistribution => _ratingDistribution;
  Map<String, dynamic>? get earningsStats => _earningsStats;
  List<Map<String, dynamic>> get monthlyRevenue => _monthlyRevenue;
  List<Map<String, dynamic>> get transactions => _transactions;
  Map<String, dynamic>? get reports => _reports;

  // ── Convenience stats ─────────────────────────────────────────────
  int get totalBookings => int.tryParse(_dashboardStats?['total_bookings']?.toString() ?? '0') ?? 0;
  int get pendingBookings => int.tryParse(_dashboardStats?['pending_bookings']?.toString() ?? '0') ?? 0;
  int get confirmedBookings => int.tryParse(_dashboardStats?['confirmed_bookings']?.toString() ?? '0') ?? 0;
  int get completedEvents => int.tryParse(_dashboardStats?['completed_bookings']?.toString() ?? '0') ?? 0;
  double get totalEarnings => double.tryParse(_earningsStats?['total_revenue']?.toString() ?? '0') ?? 0;
  double get pendingPayments => double.tryParse(_earningsStats?['pending_amount']?.toString() ?? '0') ?? 0;
  double get avgRating => double.tryParse(_ratingDistribution?['avg_rating']?.toString() ?? '0') ?? 0;
  int get totalReviews => int.tryParse(_ratingDistribution?['total_reviews']?.toString() ?? '0') ?? 0;
  int get pendingCustomRequests => _customRequests.where((r) => r.isPending || r.isQuoteRequested).length;
  int get sentQuotations => _quotations.where((q) => q.isSent).length;

  String get vendorStatus => _vendorProfile?['status'] ?? 'pending';
  bool get isApproved => vendorStatus == 'approved';
  bool get isPublished => _vendorProfile?['is_published'] == 1 || _vendorProfile?['is_published'] == true;

  // ── Load full dashboard ───────────────────────────────────────────
  Future<void> loadDashboard() async {
    _setLoading(true);
    await Future.wait([
      fetchProfile(),
      fetchEarnings(),
    ]);
    _setLoading(false);
  }

  // ── Profile ───────────────────────────────────────────────────────
  Future<void> fetchProfile() async {
    final res = await VendorApiService.getProfile();
    if (res['success'] == true && res['data'] != null) {
      _vendorProfile = res['data'];
      _dashboardStats = res['data']['stats'];
      if (res['data']['portfolio'] != null) {
        _portfolio = (res['data']['portfolio'] as List)
            .map((p) => p['image_url'].toString())
            .toList();
      }
    } else {
      _vendorProfile ??= _demoProfile();
      _dashboardStats ??= _demoStats();
    }
    notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    final res = await VendorApiService.updateProfile(data);
    if (res['success'] == true) {
      await fetchProfile();
      return true;
    }
    return false;
  }

  // ── Services ──────────────────────────────────────────────────────
  Future<void> fetchServices() async {
    final res = await VendorApiService.getServices();
    if (res['success'] == true && res['data'] != null) {
      _services = (res['data'] as List)
          .map((s) => VendorServiceModel.fromJson(s))
          .toList();
    } else {
      _services = _demoServices();
    }
    notifyListeners();
  }

  Future<bool> addService(Map<String, dynamic> data) async {
    final res = await VendorApiService.addService(data);
    if (res['success'] == true) { await fetchServices(); return true; }
    return false;
  }

  Future<bool> updateService(Map<String, dynamic> data) async {
    final res = await VendorApiService.updateService(data);
    if (res['success'] == true) { await fetchServices(); return true; }
    return false;
  }

  Future<bool> deleteService(int id) async {
    final res = await VendorApiService.deleteService(id);
    if (res['success'] == true) { _services.removeWhere((s) => s.id == id); notifyListeners(); return true; }
    return false;
  }

  Future<bool> toggleService(int id) async {
    final res = await VendorApiService.toggleService(id);
    if (res['success'] == true) { await fetchServices(); return true; }
    return false;
  }

  // ── Packages ──────────────────────────────────────────────────────
  Future<void> fetchPackages() async {
    final res = await VendorApiService.getPackages();
    if (res['success'] == true && res['data'] != null) {
      _packages = (res['data'] as List)
          .map((p) => VendorPackageModel.fromJson(p))
          .toList();
    } else {
      _packages = _demoPackages();
    }
    notifyListeners();
  }

  Future<bool> addPackage(Map<String, dynamic> data) async {
    final res = await VendorApiService.addPackage(data);
    if (res['success'] == true) { await fetchPackages(); return true; }
    return false;
  }

  Future<bool> updatePackage(Map<String, dynamic> data) async {
    final res = await VendorApiService.updatePackage(data);
    if (res['success'] == true) { await fetchPackages(); return true; }
    return false;
  }

  Future<bool> deletePackage(int id) async {
    final res = await VendorApiService.deletePackage(id);
    if (res['success'] == true) { _packages.removeWhere((p) => p.id == id); notifyListeners(); return true; }
    return false;
  }

  // ── Bookings ──────────────────────────────────────────────────────
  Future<void> fetchBookings({String? status}) async {
    final res = await VendorApiService.getBookings(status: status);
    if (res['success'] == true && res['data'] != null) {
      _bookings = (res['data'] as List).map((b) => BookingModel.fromJson(b)).toList();
    } else {
      _bookings = _demoBookings();
    }
    notifyListeners();
  }

  Future<bool> updateBookingStatus(int bookingId, String status,
      {String? notes, String? cancelReason}) async {
    final res = await VendorApiService.updateBookingStatus(
        bookingId, status, notes: notes, cancelReason: cancelReason);
    if (res['success'] == true) {
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx >= 0) {
        _bookings[idx] = BookingModel(
          id: _bookings[idx].id,
          bookingNumber: _bookings[idx].bookingNumber,
          customerId: _bookings[idx].customerId,
          vendorId: _bookings[idx].vendorId,
          businessName: _bookings[idx].businessName,
          categoryName: _bookings[idx].categoryName,
          customerName: _bookings[idx].customerName,
          customerPhone: _bookings[idx].customerPhone,
          weddingDate: _bookings[idx].weddingDate,
          venueLocation: _bookings[idx].venueLocation,
          guestCount: _bookings[idx].guestCount,
          specialRequirements: _bookings[idx].specialRequirements,
          totalPrice: _bookings[idx].totalPrice,
          status: status,
          paymentStatus: _bookings[idx].paymentStatus,
          createdAt: _bookings[idx].createdAt,
        );
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  // ── Custom Package Requests ───────────────────────────────────────
  Future<void> fetchCustomRequests({String? status}) async {
    final res = await VendorApiService.getCustomRequests(status: status);
    if (res['success'] == true && res['data'] != null) {
      _customRequests = (res['data'] as List)
          .map((r) => CustomPackageRequestModel.fromJson(r))
          .toList();
    } else {
      _customRequests = _demoCustomRequests();
    }
    notifyListeners();
  }

  // ── Quotations ────────────────────────────────────────────────────
  Future<void> fetchQuotations({String? status}) async {
    final res = await VendorApiService.getQuotations(status: status);
    if (res['success'] == true && res['data'] != null) {
      _quotations = (res['data'] as List)
          .map((q) => QuotationModel.fromJson(q))
          .toList();
    } else {
      _quotations = _demoQuotations();
    }
    notifyListeners();
  }

  Future<bool> createQuotation(Map<String, dynamic> data) async {
    final res = await VendorApiService.createQuotation(data);
    if (res['success'] == true) { await fetchQuotations(); return true; }
    return false;
  }

  Future<bool> sendQuotation(int quotationId) async {
    final res = await VendorApiService.sendQuotation(quotationId);
    if (res['success'] == true) {
      final idx = _quotations.indexWhere((q) => q.id == quotationId);
      if (idx >= 0) {
        final q = _quotations[idx];
        _quotations[idx] = QuotationModel.fromJson({
          ...{
            'id': q.id, 'quotation_number': q.quotationNumber,
            'vendor_id': q.vendorId, 'customer_id': q.customerId,
            'quotation_type': q.quotationType, 'subtotal': q.subtotal,
            'additional_charges': q.additionalCharges, 'discount_amount': q.discountAmount,
            'tax_amount': q.taxAmount, 'grand_total': q.grandTotal,
            'validity_days': q.validityDays, 'status': 'Sent',
            'customer_name': q.customerName, 'customer_phone': q.customerPhone,
          }
        });
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  Future<bool> withdrawQuotation(int quotationId) async {
    final res = await VendorApiService.withdrawQuotation(quotationId);
    if (res['success'] == true) { await fetchQuotations(); return true; }
    return false;
  }

  // ── Availability ──────────────────────────────────────────────────
  Future<void> fetchAvailability(String month) async {
    final res = await VendorApiService.getAvailability(month);
    if (res['success'] == true && res['data'] != null) {
      final data = res['data'];
      if (data['availability'] != null) {
        _availability = (data['availability'] as List)
            .map((a) => AvailabilityModel.fromJson(a))
            .toList();
      }
      if (data['booked_dates'] != null) {
        _bookedDates = (data['booked_dates'] as List)
            .map((b) => BookedDateModel.fromJson(b))
            .toList();
      }
    }
    notifyListeners();
  }

  Future<bool> setAvailability(String date, bool isAvailable, {String? notes}) async {
    final res = await VendorApiService.setAvailability(date, isAvailable, notes: notes);
    if (res['success'] == true) {
      final month = date.substring(0, 7);
      await fetchAvailability(month);
      return true;
    }
    return false;
  }

  // ── Gallery ───────────────────────────────────────────────────────
  Future<bool> uploadGalleryImage(String imageUrl, {String caption = 'Portfolio'}) async {
    final res = await VendorApiService.uploadGalleryImage(imageUrl, caption: caption);
    if (res['success'] == true) { _portfolio.insert(0, imageUrl); notifyListeners(); return true; }
    return false;
  }

  // ── Reviews ───────────────────────────────────────────────────────
  Future<void> fetchReviews() async {
    final res = await VendorApiService.getReviews();
    if (res['success'] == true && res['data'] != null) {
      _ratingDistribution = res['data']['distribution'];
      if (res['data']['reviews'] != null) {
        _reviews = (res['data']['reviews'] as List)
            .map((r) => ReviewModel.fromJson(r))
            .toList();
      }
    } else {
      _ratingDistribution = {'avg_rating': 4.7, 'total_reviews': 12};
      _reviews = _demoReviews();
    }
    notifyListeners();
  }

  Future<bool> replyToReview(int reviewId, String reply) async {
    final res = await VendorApiService.replyToReview(reviewId, reply);
    if (res['success'] == true) { await fetchReviews(); return true; }
    return false;
  }

  // ── Offers ────────────────────────────────────────────────────────
  Future<void> fetchOffers() async {
    final res = await VendorApiService.getOffers();
    if (res['success'] == true && res['data'] != null) {
      _offers = (res['data'] as List).map((o) => VendorOfferModel.fromJson(o)).toList();
    } else {
      _offers = _demoOffers();
    }
    notifyListeners();
  }

  Future<bool> addOffer(Map<String, dynamic> data) async {
    final res = await VendorApiService.addOffer(data);
    if (res['success'] == true) { await fetchOffers(); return true; }
    return false;
  }

  Future<bool> toggleOffer(int offerId) async {
    final res = await VendorApiService.toggleOffer(offerId);
    if (res['success'] == true) { await fetchOffers(); return true; }
    return false;
  }

  Future<bool> deleteOffer(int offerId) async {
    final res = await VendorApiService.deleteOffer(offerId);
    if (res['success'] == true) { _offers.removeWhere((o) => o.id == offerId); notifyListeners(); return true; }
    return false;
  }

  // ── Staff ─────────────────────────────────────────────────────────
  Future<void> fetchStaff() async {
    final res = await VendorApiService.getStaff();
    if (res['success'] == true && res['data'] != null) {
      _staff = (res['data'] as List).map((s) => VendorStaffModel.fromJson(s)).toList();
    }
    notifyListeners();
  }

  Future<bool> addStaff(Map<String, dynamic> data) async {
    final res = await VendorApiService.addStaff(data);
    if (res['success'] == true) { await fetchStaff(); return true; }
    return false;
  }

  Future<bool> deleteStaff(int staffId) async {
    final res = await VendorApiService.deleteStaff(staffId);
    if (res['success'] == true) { _staff.removeWhere((s) => s.id == staffId); notifyListeners(); return true; }
    return false;
  }

  // ── Messages ──────────────────────────────────────────────────────
  Future<void> fetchConversations() async {
    final res = await VendorApiService.getConversations();
    if (res['success'] == true && res['data'] != null) {
      _conversations = (res['data'] as List)
          .map((c) => ConversationModel.fromJson(c))
          .toList();
    }
    notifyListeners();
  }

  Future<void> fetchMessages(int customerId, int vendorId) async {
    final res = await VendorApiService.getMessages(customerId, vendorId);
    if (res['success'] == true && res['data'] != null) {
      _activeConversation = (res['data'] as List)
          .map((m) => MessageModel.fromJson(m))
          .toList();
    }
    notifyListeners();
  }

  Future<bool> sendMessage(Map<String, dynamic> data) async {
    final res = await VendorApiService.sendMessage(data);
    return res['success'] == true;
  }

  // ── Earnings ──────────────────────────────────────────────────────
  Future<void> fetchEarnings({String period = 'all'}) async {
    final res = await VendorApiService.getEarnings(period: period);
    if (res['success'] == true && res['data'] != null) {
      final data = res['data'];
      _earningsStats = data['stats'];
      _ratingDistribution = data['ratings'];
      if (data['monthly'] != null) {
        _monthlyRevenue = (data['monthly'] as List)
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }
      if (data['transactions'] != null) {
        _transactions = (data['transactions'] as List)
            .map((t) => Map<String, dynamic>.from(t))
            .toList();
      }
    } else {
      _earningsStats = _demoEarningsStats();
      _monthlyRevenue = _demoMonthly();
    }
    notifyListeners();
  }

  // ── Reports ───────────────────────────────────────────────────────
  Future<void> fetchReports() async {
    final res = await VendorApiService.getReports();
    if (res['success'] == true && res['data'] != null) {
      _reports = res['data'];
    }
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────
  void _setLoading(bool val) { _isLoading = val; notifyListeners(); }

  // ── Demo data (offline / error fallback) ─────────────────────────
  Map<String, dynamic> _demoProfile() => {
    'id': 1, 'business_name': 'Grand Palace Events', 'owner_name': 'Rajesh Sharma',
    'city': 'Udaipur', 'status': 'approved', 'is_published': 1,
    'starting_price': 250000, 'rating': 4.9, 'total_reviews': 38,
    'description': 'Luxury wedding venue with royal heritage.',
    'logo_url': 'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=400',
    'category_name': 'Venue', 'experience_years': 12,
  };

  Map<String, dynamic> _demoStats() => {
    'total_bookings': 24, 'pending_bookings': 3, 'confirmed_bookings': 8,
    'completed_bookings': 11, 'cancelled_bookings': 2,
    'total_earnings': 2850000, 'pending_payments': 450000,
  };

  Map<String, dynamic> _demoEarningsStats() => {
    'total_bookings': 24, 'completed_events': 11, 'total_revenue': 2850000,
    'received_amount': 2400000, 'pending_amount': 450000,
    'cancelled_bookings': 2, 'avg_booking_value': 118750,
  };

  List<Map<String, dynamic>> _demoMonthly() => [
    {'month': '2026-04', 'month_label': 'Apr 2026', 'bookings': 2, 'revenue': 450000},
    {'month': '2026-05', 'month_label': 'May 2026', 'bookings': 3, 'revenue': 620000},
    {'month': '2026-06', 'month_label': 'Jun 2026', 'bookings': 1, 'revenue': 280000},
    {'month': '2026-07', 'month_label': 'Jul 2026', 'bookings': 4, 'revenue': 750000},
    {'month': '2026-08', 'month_label': 'Aug 2026', 'bookings': 3, 'revenue': 540000},
    {'month': '2026-09', 'month_label': 'Sep 2026', 'bookings': 5, 'revenue': 980000},
  ];

  List<VendorServiceModel> _demoServices() => [
    VendorServiceModel(id: 1, vendorId: 1, serviceName: 'Lakeside Lawn Wedding', categoryId: 1,
        categoryName: 'Venue', startingPrice: 250000, duration: '1 Day',
        capacity: 500, features: ['Lakeside view', 'Royal decor', 'Parking'],
        images: ['https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=600']),
    VendorServiceModel(id: 2, vendorId: 1, serviceName: 'Grand Banquet Hall', categoryId: 1,
        categoryName: 'Venue', startingPrice: 180000, duration: '1 Day', capacity: 300,
        features: ['AC Hall', 'Crystal chandelier', 'Stage setup'],
        images: ['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=600']),
  ];

  List<VendorPackageModel> _demoPackages() => [
    VendorPackageModel(id: 1, vendorId: 1, packageName: 'Royal 2-Day Package',
        packagePrice: 500000, discountPercentage: 10,
        includedServices: ['Lakeside Lawn', 'Banquet Hall', 'Bridal Suite'],
        duration: '2 Days'),
  ];

  List<BookingModel> _demoBookings() => [
    BookingModel(
      id: 1,
      bookingNumber: 'WED-2026-8801',
      customerId: 2,
      vendorId: 1,
      customerName: 'Aarav & Ananya',
      customerPhone: '+91 98765 12345',
      weddingDate: '2026-12-15',
      venueLocation: 'Grand Palace Resort, Udaipur, Rajasthan',
      guestCount: 450,
      totalPrice: 1600000,
      specialRequirements: 'Royal Mandap Decor with 450 guest seating & gourmet dining arrangement.',
      status: 'Confirmed',
      paymentStatus: 'paid',
      createdAt: '2026-09-28',
    ),
    BookingModel(
      id: 2,
      bookingNumber: 'WED-2026-8802',
      customerId: 3,
      vendorId: 1,
      customerName: 'Aarav & Ananya',
      customerPhone: '+91 98765 12345',
      weddingDate: '2026-12-12',
      venueLocation: 'Pink City Palace, Jaipur, Rajasthan',
      guestCount: 300,
      totalPrice: 450000,
      specialRequirements: 'Traditional Sangeet night setup with brass band & stage lighting.',
      status: 'Confirmed',
      paymentStatus: 'paid',
      createdAt: '2026-09-28',
    ),
  ];

  List<CustomPackageRequestModel> _demoCustomRequests() => [
    CustomPackageRequestModel(id: 1, packageId: 1, packageUid: 'PKG-001',
        packageName: 'Dream Royal Wedding', categoryName: 'Venue',
        estimatedPrice: 300000, quotedPrice: 0, status: 'Pending',
        weddingDate: '2026-12-20', weddingLocation: 'Udaipur',
        guestCount: 350, budget: 1500000, weddingStyle: 'Royal Traditional',
        packageStatus: 'Submitted', customerName: 'Rohan Mehta',
        customerPhone: '+91 98765 11122'),
  ];

  List<QuotationModel> _demoQuotations() => [
    QuotationModel(id: 1, quotationNumber: 'QT-2026-AB12CD', vendorId: 1, customerId: 2,
        quotationType: 'inquiry', subtotal: 280000, additionalCharges: 20000,
        discountAmount: 15000, taxAmount: 0, grandTotal: 285000,
        validityDays: 7, status: 'Sent', customerName: 'Aarav Sharma',
        customerPhone: '+91 98765 43211',
        items: [QuotationItemModel(id: 1, quotationId: 1, itemName: 'Lakeside Lawn Booking',
            quantity: 1, unitPrice: 280000, subtotal: 280000)]),
  ];

  List<ReviewModel> _demoReviews() => [
    ReviewModel(id: 1, bookingId: 1, customerId: 2, vendorId: 1,
        rating: 5, comment: 'Absolute perfection! The lakeside view was stunning.',
        customerName: 'Aarav Sharma', createdAt: '2026-09-15'),
  ];

  List<VendorOfferModel> _demoOffers() => [
    VendorOfferModel(id: 1, vendorId: 1, title: 'Early Bird 2027 Discount',
        offerType: 'percentage', couponCode: 'ROYAL2027',
        discountPercentage: 15, discountFlat: 0,
        minBookingAmount: 200000, validFrom: '2026-10-01', validUntil: '2026-12-31',
        usedCount: 3, isActive: true),
  ];
}
