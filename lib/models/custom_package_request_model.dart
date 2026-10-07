// lib/models/custom_package_request_model.dart

class CustomPackageRequestModel {
  final int id;
  final int packageId;
  final String packageUid;
  final String packageName;
  final int? vendorId;
  final int? categoryId;
  final String categoryName;
  final String? serviceName;
  final String? customDescription;
  final double estimatedPrice;
  final double quotedPrice;
  final String status;
  final int? quotationId;
  final String? vendorNotes;
  final String? createdAt;
  // From custom_packages JOIN
  final String weddingDate;
  final String weddingLocation;
  final int guestCount;
  final double budget;
  final String weddingStyle;
  final String? specialRequirements;
  final String packageStatus;
  // Customer info
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  // Existing quotation
  final Map<String, dynamic>? existingQuotation;

  CustomPackageRequestModel({
    required this.id,
    required this.packageId,
    required this.packageUid,
    required this.packageName,
    this.vendorId,
    this.categoryId,
    required this.categoryName,
    this.serviceName,
    this.customDescription,
    required this.estimatedPrice,
    required this.quotedPrice,
    required this.status,
    this.quotationId,
    this.vendorNotes,
    this.createdAt,
    required this.weddingDate,
    required this.weddingLocation,
    required this.guestCount,
    required this.budget,
    required this.weddingStyle,
    this.specialRequirements,
    required this.packageStatus,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    this.existingQuotation,
  });

  bool get isPending => status == 'Pending';
  bool get isQuoteRequested => status == 'Quote Requested';
  bool get isQuoted => status == 'Quoted';
  bool get isAccepted => status == 'Accepted';
  bool get isRejected => status == 'Rejected';
  bool get hasQuotation => quotationId != null;

  factory CustomPackageRequestModel.fromJson(Map<String, dynamic> json) =>
      CustomPackageRequestModel(
        id: _parseInt(json['id']),
        packageId: _parseInt(json['package_id']),
        packageUid: json['package_uid'] ?? '',
        packageName: json['package_name'] ?? '',
        vendorId: json['vendor_id'] != null ? _parseInt(json['vendor_id']) : null,
        categoryId: json['category_id'] != null ? _parseInt(json['category_id']) : null,
        categoryName: json['category_name'] ?? '',
        serviceName: json['service_name'],
        customDescription: json['custom_description'],
        estimatedPrice: _parseDouble(json['estimated_price']),
        quotedPrice: _parseDouble(json['quoted_price']),
        status: json['status'] ?? 'Pending',
        quotationId: json['quotation_id'] != null ? _parseInt(json['quotation_id']) : null,
        vendorNotes: json['vendor_notes'],
        createdAt: json['created_at'],
        weddingDate: json['wedding_date'] ?? '',
        weddingLocation: json['wedding_location'] ?? '',
        guestCount: json['guest_count'] != null ? _parseInt(json['guest_count']) : 100,
        budget: _parseDouble(json['budget']),
        weddingStyle: json['wedding_style'] ?? '',
        specialRequirements: json['special_requirements'],
        packageStatus: json['package_status'] ?? '',
        customerName: json['customer_name'] ?? '',
        customerPhone: json['customer_phone'] ?? '',
        customerEmail: json['customer_email'],
        existingQuotation: null,
      );

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
