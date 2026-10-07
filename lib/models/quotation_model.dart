// lib/models/quotation_model.dart

class QuotationItemModel {
  final int id;
  final int quotationId;
  final String itemName;
  final String? description;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  QuotationItemModel({
    required this.id,
    required this.quotationId,
    required this.itemName,
    this.description,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory QuotationItemModel.fromJson(Map<String, dynamic> json) =>
      QuotationItemModel(
        id: _parseInt(json['id']),
        quotationId: _parseInt(json['quotation_id']),
        itemName: json['item_name'] ?? '',
        description: json['description'],
        quantity: _parseInt(json['quantity']),
        unitPrice: _parseDouble(json['unit_price']),
        subtotal: _parseDouble(json['subtotal']),
      );

  Map<String, dynamic> toJson() => {
    'item_name': itemName,
    'description': description,
    'quantity': quantity,
    'unit_price': unitPrice,
  };

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}

class QuotationModel {
  final int id;
  final String quotationNumber;
  final int vendorId;
  final int customerId;
  final int? bookingId;
  final int? customPackageId;
  final int? packageServiceId;
  final String quotationType;
  final double subtotal;
  final double additionalCharges;
  final double discountAmount;
  final double taxAmount;
  final double grandTotal;
  final String? paymentTerms;
  final int validityDays;
  final String? validUntil;
  final String? notes;
  final String? termsConditions;
  final String status;
  final String? sentAt;
  final String? customerResponseAt;
  final String? createdAt;
  // From JOIN
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final List<QuotationItemModel> items;

  QuotationModel({
    required this.id,
    required this.quotationNumber,
    required this.vendorId,
    required this.customerId,
    this.bookingId,
    this.customPackageId,
    this.packageServiceId,
    required this.quotationType,
    required this.subtotal,
    required this.additionalCharges,
    required this.discountAmount,
    required this.taxAmount,
    required this.grandTotal,
    this.paymentTerms,
    required this.validityDays,
    this.validUntil,
    this.notes,
    this.termsConditions,
    required this.status,
    this.sentAt,
    this.customerResponseAt,
    this.createdAt,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.items = const [],
  });

  bool get isDraft => status == 'Draft';
  bool get isSent => status == 'Sent';
  bool get isAccepted => status == 'Accepted';
  bool get isRejected => status == 'Rejected';
  bool get isExpired => status == 'Expired';
  bool get isWithdrawn => status == 'Withdrawn';
  bool get isActive => status == 'Sent' || status == 'Viewed';

  bool get isExpiredByDate {
    if (validUntil == null) return false;
    return DateTime.tryParse(validUntil!)?.isBefore(DateTime.now()) ?? false;
  }

  factory QuotationModel.fromJson(Map<String, dynamic> json) {
    List<QuotationItemModel> items = [];
    if (json['items'] != null && json['items'] is List) {
      items = (json['items'] as List)
          .map((i) => QuotationItemModel.fromJson(i))
          .toList();
    }
    return QuotationModel(
      id: _parseInt(json['id']),
      quotationNumber: json['quotation_number'] ?? '',
      vendorId: _parseInt(json['vendor_id']),
      customerId: _parseInt(json['customer_id']),
      bookingId: json['booking_id'] != null ? _parseInt(json['booking_id']) : null,
      customPackageId: json['custom_package_id'] != null ? _parseInt(json['custom_package_id']) : null,
      packageServiceId: json['package_service_id'] != null ? _parseInt(json['package_service_id']) : null,
      quotationType: json['quotation_type'] ?? 'inquiry',
      subtotal: _parseDouble(json['subtotal']),
      additionalCharges: _parseDouble(json['additional_charges']),
      discountAmount: _parseDouble(json['discount_amount']),
      taxAmount: _parseDouble(json['tax_amount']),
      grandTotal: _parseDouble(json['grand_total']),
      paymentTerms: json['payment_terms'],
      validityDays: _parseInt(json['validity_days']),
      validUntil: json['valid_until'],
      notes: json['notes'],
      termsConditions: json['terms_conditions'],
      status: json['status'] ?? 'Draft',
      sentAt: json['sent_at'],
      customerResponseAt: json['customer_response_at'],
      createdAt: json['created_at'],
      customerName: json['customer_name'],
      customerPhone: json['customer_phone'],
      customerEmail: json['customer_email'],
      items: items,
    );
  }

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
