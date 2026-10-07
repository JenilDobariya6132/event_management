// lib/models/package_quote_model.dart

class PackageQuoteModel {
  final int id;
  final int packageId;
  final int? vendorId;
  final String vendorName;
  final double originalPrice;
  final double quotedPrice;
  final double discountOffered;
  final String? quoteNotes;
  final String status; // Pending, Sent, Viewed, Accepted, Rejected, Expired
  final String? expiresAt;
  final String? customerResponseAt;
  final String? createdAt;
  // From JOIN
  final String? businessName;
  final double vendorRating;

  PackageQuoteModel({
    required this.id,
    required this.packageId,
    this.vendorId,
    required this.vendorName,
    required this.originalPrice,
    required this.quotedPrice,
    required this.discountOffered,
    this.quoteNotes,
    required this.status,
    this.expiresAt,
    this.customerResponseAt,
    this.createdAt,
    this.businessName,
    this.vendorRating = 0.0,
  });

  factory PackageQuoteModel.fromJson(Map<String, dynamic> json) {
    return PackageQuoteModel(
      id: _parseInt(json['id']),
      packageId: _parseInt(json['package_id']),
      vendorId: json['vendor_id'] != null ? _parseInt(json['vendor_id']) : null,
      vendorName: json['vendor_name'] ?? json['business_name'] ?? 'Vendor',
      originalPrice: _parseDouble(json['original_price']),
      quotedPrice: _parseDouble(json['quoted_price']),
      discountOffered: _parseDouble(json['discount_offered']),
      quoteNotes: json['quote_notes'],
      status: json['status'] ?? 'Pending',
      expiresAt: json['expires_at'],
      customerResponseAt: json['customer_response_at'],
      createdAt: json['created_at'],
      businessName: json['business_name'],
      vendorRating: _parseDouble(json['vendor_rating']),
    );
  }

  bool get isPending => status == 'Pending';
  bool get isSent => status == 'Sent';
  bool get isAccepted => status == 'Accepted';
  bool get isRejected => status == 'Rejected';
  bool get isExpired => status == 'Expired';
  bool get hasDiscount => discountOffered > 0;
  double get savings => originalPrice - quotedPrice;

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
