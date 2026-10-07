// lib/models/vendor_offer_model.dart

class VendorOfferModel {
  final int id;
  final int vendorId;
  final String title;
  final String? description;
  final String offerType;
  final String? couponCode;
  final double discountPercentage;
  final double discountFlat;
  final double? maxDiscount;
  final double minBookingAmount;
  final String validFrom;
  final String validUntil;
  final int? maxUses;
  final int usedCount;
  final bool isActive;
  final String? createdAt;

  VendorOfferModel({
    required this.id,
    required this.vendorId,
    required this.title,
    this.description,
    required this.offerType,
    this.couponCode,
    required this.discountPercentage,
    required this.discountFlat,
    this.maxDiscount,
    required this.minBookingAmount,
    required this.validFrom,
    required this.validUntil,
    this.maxUses,
    required this.usedCount,
    required this.isActive,
    this.createdAt,
  });

  bool get isExpired {
    final until = DateTime.tryParse(validUntil);
    return until != null && until.isBefore(DateTime.now());
  }

  bool get isMaxUsed => maxUses != null && usedCount >= maxUses!;
  bool get isEffective => isActive && !isExpired && !isMaxUsed;

  String get displayDiscount => discountPercentage > 0
      ? '${discountPercentage.toStringAsFixed(0)}% OFF'
      : '₹${discountFlat.toStringAsFixed(0)} OFF';

  factory VendorOfferModel.fromJson(Map<String, dynamic> json) =>
      VendorOfferModel(
        id: _parseInt(json['id']),
        vendorId: _parseInt(json['vendor_id']),
        title: json['title'] ?? '',
        description: json['description'],
        offerType: json['offer_type'] ?? 'percentage',
        couponCode: json['coupon_code'],
        discountPercentage: _parseDouble(json['discount_percentage']),
        discountFlat: _parseDouble(json['discount_flat']),
        maxDiscount: json['max_discount'] != null ? _parseDouble(json['max_discount']) : null,
        minBookingAmount: _parseDouble(json['min_booking_amount']),
        validFrom: json['valid_from'] ?? '',
        validUntil: json['valid_until'] ?? '',
        maxUses: json['max_uses'] != null ? _parseInt(json['max_uses']) : null,
        usedCount: _parseInt(json['used_count']),
        isActive: json['is_active'] == 1 || json['is_active'] == true,
        createdAt: json['created_at'],
      );

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
