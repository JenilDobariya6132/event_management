// lib/models/vendor_booking_model.dart

class VendorBookingItemModel {
  final int id;
  final String serviceName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  VendorBookingItemModel({
    required this.id,
    required this.serviceName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory VendorBookingItemModel.fromJson(Map<String, dynamic> json) {
    return VendorBookingItemModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      serviceName: json['service_name']?.toString() ?? 'Service Item',
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '0') ?? 0.0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'service_name': serviceName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'subtotal': subtotal,
      };
}

class CustomPackageItemModel {
  final int id;
  final String serviceName;
  final String categoryName;
  final String vendorName;
  final int vendorId;
  final int quantity;
  final double unitPrice;
  final double additionalPrice;
  final double totalPrice;
  final String status;
  final String? notes;

  CustomPackageItemModel({
    required this.id,
    required this.serviceName,
    required this.categoryName,
    required this.vendorName,
    required this.vendorId,
    required this.quantity,
    required this.unitPrice,
    required this.additionalPrice,
    required this.totalPrice,
    required this.status,
    this.notes,
  });

  factory CustomPackageItemModel.fromJson(Map<String, dynamic> json) {
    return CustomPackageItemModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      serviceName: json['service_name']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? '',
      vendorName: json['vendor_name']?.toString() ?? 'Assigned Vendor',
      vendorId: int.tryParse(json['vendor_id']?.toString() ?? '0') ?? 0,
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '0') ?? 0.0,
      additionalPrice: double.tryParse(json['additional_price']?.toString() ?? '0') ?? 0.0,
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'Active',
      notes: json['notes']?.toString(),
    );
  }
}

class VendorQuotationInfoModel {
  final int quotationId;
  final String quotationNumber;
  final double originalPrice;
  final double quotedPrice;
  final double discountOffered;
  final String quotationNotes;
  final String quotationStatus;
  final String? createdAt;

  VendorQuotationInfoModel({
    required this.quotationId,
    required this.quotationNumber,
    required this.originalPrice,
    required this.quotedPrice,
    required this.discountOffered,
    required this.quotationNotes,
    required this.quotationStatus,
    this.createdAt,
  });

  factory VendorQuotationInfoModel.fromJson(Map<String, dynamic> json) {
    return VendorQuotationInfoModel(
      quotationId: int.tryParse(json['quotation_id']?.toString() ?? '0') ?? 0,
      quotationNumber: json['quotation_number']?.toString() ?? 'QT-1001',
      originalPrice: double.tryParse(json['original_price']?.toString() ?? '0') ?? 0.0,
      quotedPrice: double.tryParse(json['quoted_price']?.toString() ?? '0') ?? 0.0,
      discountOffered: double.tryParse(json['discount_offered']?.toString() ?? '0') ?? 0.0,
      quotationNotes: json['quotation_notes']?.toString() ?? '',
      quotationStatus: json['quotation_status']?.toString() ?? 'Accepted',
      createdAt: json['created_at']?.toString(),
    );
  }
}

class VendorBookingModel {
  final int id;
  final String bookingNumber;
  final int customerId;
  final int vendorId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;

  final String weddingDate;
  final String weddingTime;
  final String venueLocation;
  final int guestCount;
  final String weddingType;
  final String weddingStyle;

  final String selectedVendor;
  final String serviceCategory;
  final String serviceName;
  final String packageName;
  final String packageDescription;

  final List<VendorBookingItemModel> selectedServices;

  final double subtotal;
  final double additionalCharges;
  final double discount;
  final double tax;
  final double grandTotal;
  final double advancePayment;
  final double remainingAmount;

  final String paymentStatus;
  final String paymentMethod;
  final String transactionId;
  final String bookingDate;
  final String bookingStatus;

  final String customerSpecialRequirements;
  final String customerNotes;
  final String vendorNotes;
  final String cancellationReason;
  final String? completedAt;

  final List<String> referenceImages;

  // Customized Package Section
  final bool isCustomPackage;
  final int? customPackageId;
  final String? customPackageUid;
  final String? customPackageName;
  final double? customPackageTotal;
  final List<CustomPackageItemModel> customPackageServices;
  final List<String> otherVendors;
  final VendorQuotationInfoModel? quotationInfo;

  VendorBookingModel({
    required this.id,
    required this.bookingNumber,
    required this.customerId,
    required this.vendorId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.weddingDate,
    required this.weddingTime,
    required this.venueLocation,
    required this.guestCount,
    required this.weddingType,
    required this.weddingStyle,
    required this.selectedVendor,
    required this.serviceCategory,
    required this.serviceName,
    required this.packageName,
    required this.packageDescription,
    required this.selectedServices,
    required this.subtotal,
    required this.additionalCharges,
    required this.discount,
    required this.tax,
    required this.grandTotal,
    required this.advancePayment,
    required this.remainingAmount,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.transactionId,
    required this.bookingDate,
    required this.bookingStatus,
    required this.customerSpecialRequirements,
    required this.customerNotes,
    required this.vendorNotes,
    required this.cancellationReason,
    this.completedAt,
    required this.referenceImages,
    this.isCustomPackage = false,
    this.customPackageId,
    this.customPackageUid,
    this.customPackageName,
    this.customPackageTotal,
    this.customPackageServices = const [],
    this.otherVendors = const [],
    this.quotationInfo,
  });

  factory VendorBookingModel.fromJson(Map<String, dynamic> json) {
    // Check if json is nested detail object or list item object
    final Map<String, dynamic> customerObj = json['customer'] is Map ? json['customer'] : {};
    final Map<String, dynamic> weddingObj = json['wedding'] is Map ? json['wedding'] : {};
    final Map<String, dynamic> serviceObj = json['service'] is Map ? json['service'] : {};
    final Map<String, dynamic> priceObj = json['price_summary'] is Map ? json['price_summary'] : {};
    final Map<String, dynamic> paymentObj = json['payment'] is Map ? json['payment'] : {};
    final Map<String, dynamic> notesObj = json['notes'] is Map ? json['notes'] : {};
    final Map<String, dynamic>? customPkgObj = json['customized_package'] is Map ? json['customized_package'] : null;

    final int idVal = int.tryParse((json['booking_id'] ?? json['id'])?.toString() ?? '0') ?? 0;
    final String bookingNumVal = json['booking_number']?.toString() ?? 'BK-2026-${100 + idVal}';

    // Parse Selected Services
    List<VendorBookingItemModel> servicesList = [];
    if (json['selected_services'] is List) {
      servicesList = (json['selected_services'] as List)
          .map((s) => VendorBookingItemModel.fromJson(s is Map<String, dynamic> ? s : Map<String, dynamic>.from(s)))
          .toList();
    } else if (json['items'] is List) {
      servicesList = (json['items'] as List)
          .map((s) => VendorBookingItemModel.fromJson(s is Map<String, dynamic> ? s : Map<String, dynamic>.from(s)))
          .toList();
    }

    // Parse Custom Package details
    bool hasCustomPkg = customPkgObj != null || json['custom_package_id'] != null;
    List<CustomPackageItemModel> cpServices = [];
    List<String> otherV = [];
    VendorQuotationInfoModel? quote;

    if (customPkgObj != null) {
      if (customPkgObj['services_included'] is List) {
        cpServices = (customPkgObj['services_included'] as List)
            .map((cs) => CustomPackageItemModel.fromJson(cs is Map<String, dynamic> ? cs : Map<String, dynamic>.from(cs)))
            .toList();
      }
      if (customPkgObj['other_vendors'] is List) {
        otherV = (customPkgObj['other_vendors'] as List).map((v) => v.toString()).toList();
      }
      if (customPkgObj['quotation'] is Map) {
        quote = VendorQuotationInfoModel.fromJson(Map<String, dynamic>.from(customPkgObj['quotation']));
      }
    }

    // Amounts
    final double gTotal = double.tryParse((priceObj['grand_total'] ?? json['total_price'] ?? json['total_amount'])?.toString() ?? '0') ?? 0.0;
    final double advPaid = double.tryParse((priceObj['advance_payment'] ?? json['advance_paid'])?.toString() ?? '0') ?? 0.0;
    final double remAmt = double.tryParse(priceObj['remaining_amount']?.toString() ?? '') ?? (gTotal > advPaid ? gTotal - advPaid : 0.0);

    // Reference Images
    List<String> refImages = [];
    if (json['reference_images'] is List) {
      refImages = (json['reference_images'] as List).map((i) => i.toString()).toList();
    }

    return VendorBookingModel(
      id: idVal,
      bookingNumber: bookingNumVal,
      customerId: int.tryParse((customerObj['customer_id'] ?? json['customer_id'])?.toString() ?? '0') ?? 0,
      vendorId: int.tryParse(json['vendor_id']?.toString() ?? '0') ?? 0,
      customerName: customerObj['customer_name']?.toString() ?? json['customer_name']?.toString() ?? 'Customer',
      customerPhone: customerObj['customer_phone']?.toString() ?? json['customer_phone']?.toString() ?? 'N/A',
      customerEmail: customerObj['customer_email']?.toString() ?? json['customer_email']?.toString() ?? 'N/A',
      weddingDate: weddingObj['wedding_date']?.toString() ?? json['wedding_date']?.toString() ?? '2026-12-15',
      weddingTime: weddingObj['wedding_time']?.toString() ?? json['wedding_time']?.toString() ?? '10:00 AM',
      venueLocation: weddingObj['wedding_location']?.toString() ?? json['venue_location']?.toString() ?? 'Udaipur, Rajasthan',
      guestCount: int.tryParse((weddingObj['guest_count'] ?? json['guest_count'])?.toString() ?? '100') ?? 100,
      weddingType: weddingObj['wedding_type']?.toString() ?? json['wedding_type']?.toString() ?? 'Full Wedding',
      weddingStyle: weddingObj['wedding_style']?.toString() ?? json['wedding_style']?.toString() ?? 'Royal Traditional',
      selectedVendor: serviceObj['selected_vendor']?.toString() ?? json['business_name']?.toString() ?? 'Vendor',
      serviceCategory: serviceObj['service_category']?.toString() ?? json['category_name']?.toString() ?? 'Event Management',
      serviceName: serviceObj['service_name']?.toString() ?? json['service_name']?.toString() ?? json['package_name']?.toString() ?? 'Wedding Package',
      packageName: serviceObj['package_name']?.toString() ?? json['package_name']?.toString() ?? json['custom_package_name']?.toString() ?? 'Luxury Wedding Package',
      packageDescription: serviceObj['package_description']?.toString() ?? json['package_description']?.toString() ?? 'Complete wedding ceremony management with full arrangements.',
      selectedServices: servicesList,
      subtotal: double.tryParse((priceObj['subtotal'] ?? json['subtotal'])?.toString() ?? '0') ?? gTotal,
      additionalCharges: double.tryParse((priceObj['additional_charges'] ?? json['additional_charges'])?.toString() ?? '0') ?? 0.0,
      discount: double.tryParse((priceObj['discount'] ?? json['discount'])?.toString() ?? '0') ?? 0.0,
      tax: double.tryParse((priceObj['tax'] ?? json['tax'])?.toString() ?? '0') ?? 0.0,
      grandTotal: gTotal,
      advancePayment: advPaid,
      remainingAmount: remAmt,
      paymentStatus: paymentObj['payment_status']?.toString() ?? json['payment_status']?.toString() ?? 'pending',
      paymentMethod: paymentObj['payment_method']?.toString() ?? json['payment_method']?.toString() ?? 'UPI / Card',
      transactionId: paymentObj['transaction_id']?.toString() ?? json['transaction_id']?.toString() ?? 'PAY-RZP-${1000 + idVal}',
      bookingDate: json['booking_date']?.toString() ?? json['created_at']?.toString() ?? '2026-09-28',
      bookingStatus: json['booking_status']?.toString() ?? json['status']?.toString() ?? 'Pending',
      customerSpecialRequirements: notesObj['customer_special_requirements']?.toString() ?? json['special_requirements']?.toString() ?? 'No special requirements.',
      customerNotes: notesObj['customer_notes']?.toString() ?? json['customer_notes']?.toString() ?? '',
      vendorNotes: notesObj['vendor_notes']?.toString() ?? json['vendor_notes']?.toString() ?? '',
      cancellationReason: notesObj['cancellation_reason']?.toString() ?? json['cancellation_reason']?.toString() ?? '',
      completedAt: json['completed_at']?.toString(),
      referenceImages: refImages,
      isCustomPackage: hasCustomPkg,
      customPackageId: customPkgObj != null ? int.tryParse(customPkgObj['custom_package_id']?.toString() ?? '') : int.tryParse(json['custom_package_id']?.toString() ?? ''),
      customPackageUid: customPkgObj?['package_uid']?.toString() ?? json['package_uid']?.toString(),
      customPackageName: customPkgObj?['package_name']?.toString() ?? json['custom_package_name']?.toString(),
      customPackageTotal: customPkgObj != null ? double.tryParse(customPkgObj['package_total']?.toString() ?? '0') : null,
      customPackageServices: cpServices,
      otherVendors: otherV,
      quotationInfo: quote,
    );
  }
}
