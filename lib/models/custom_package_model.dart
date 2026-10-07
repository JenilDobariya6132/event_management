// lib/models/custom_package_model.dart

import 'custom_package_service_model.dart';
import 'package_quote_model.dart';

class CustomPackageModel {
  final int id;
  final String packageUid;
  final int userId;
  final String packageName;
  final int? weddingId;
  final String brideName;
  final String groomName;
  final String weddingDate;
  final String weddingLocation;
  final int guestCount;
  final String weddingType;
  final String weddingStyle;
  final double budget;
  final double subtotal;
  final double discount;
  final double tax;
  final double additionalCharges;
  final double grandTotal;
  final String status;
  final String? specialRequirements;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;
  // Nested
  final List<CustomPackageServiceModel> services;
  final List<PackageQuoteModel> quotes;
  // Extra from list API
  final int serviceCount;
  final int quoteCount;
  final double budgetUsedPercent;
  final bool isOverBudget;
  // Customer info (admin view)
  final String? customerName;
  final String? customerEmail;
  final String? customerPhone;

  CustomPackageModel({
    required this.id,
    required this.packageUid,
    required this.userId,
    required this.packageName,
    this.weddingId,
    required this.brideName,
    required this.groomName,
    required this.weddingDate,
    required this.weddingLocation,
    required this.guestCount,
    required this.weddingType,
    required this.weddingStyle,
    required this.budget,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.additionalCharges,
    required this.grandTotal,
    required this.status,
    this.specialRequirements,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.services = const [],
    this.quotes = const [],
    this.serviceCount = 0,
    this.quoteCount = 0,
    this.budgetUsedPercent = 0,
    this.isOverBudget = false,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
  });

  factory CustomPackageModel.fromJson(Map<String, dynamic> json) {
    List<CustomPackageServiceModel> services = [];
    if (json['services'] != null && json['services'] is List) {
      services = (json['services'] as List)
          .map((s) => CustomPackageServiceModel.fromJson(s))
          .toList();
    }

    List<PackageQuoteModel> quotes = [];
    if (json['quotes'] != null && json['quotes'] is List) {
      quotes = (json['quotes'] as List)
          .map((q) => PackageQuoteModel.fromJson(q))
          .toList();
    }

    return CustomPackageModel(
      id: _parseInt(json['id']),
      packageUid: json['package_uid'] ?? '',
      userId: _parseInt(json['user_id']),
      packageName: json['package_name'] ?? '',
      weddingId: json['wedding_id'] != null ? _parseInt(json['wedding_id']) : null,
      brideName: json['bride_name'] ?? '',
      groomName: json['groom_name'] ?? '',
      weddingDate: json['wedding_date'] ?? '',
      weddingLocation: json['wedding_location'] ?? '',
      guestCount: json['guest_count'] != null ? _parseInt(json['guest_count']) : 100,
      weddingType: json['wedding_type'] ?? 'Full Wedding',
      weddingStyle: json['wedding_style'] ?? 'Royal Traditional',
      budget: _parseDouble(json['budget']),
      subtotal: _parseDouble(json['subtotal']),
      discount: _parseDouble(json['discount']),
      tax: _parseDouble(json['tax']),
      additionalCharges: _parseDouble(json['additional_charges']),
      grandTotal: _parseDouble(json['grand_total']),
      status: json['status'] ?? 'Draft',
      specialRequirements: json['special_requirements'],
      notes: json['notes'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      services: services,
      quotes: quotes,
      serviceCount: json['service_count'] != null ? _parseInt(json['service_count']) : services.length,
      quoteCount: json['quote_count'] != null ? _parseInt(json['quote_count']) : quotes.length,
      budgetUsedPercent: _parseDouble(json['budget_used_percent']),
      isOverBudget: json['is_over_budget'] == true || json['is_over_budget'] == 1,
      customerName: json['customer_name'],
      customerEmail: json['customer_email'],
      customerPhone: json['customer_phone'],
    );
  }

  double get remainingBudget => budget - grandTotal;

  bool get isDraft => status == 'Draft';
  bool get isSubmitted => status == 'Submitted';
  bool get isQuoteRequested => status == 'Quote Requested';
  bool get isConfirmed => status == 'Confirmed';
  bool get isCancelled => status == 'Cancelled';

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
