// lib/models/availability_model.dart

class AvailabilityModel {
  final int id;
  final int vendorId;
  final String date;
  final bool isAvailable;
  final String? notes;
  final String? bookingNumber;
  final String? bookingStatus;
  final String? customerName;

  AvailabilityModel({
    required this.id,
    required this.vendorId,
    required this.date,
    required this.isAvailable,
    this.notes,
    this.bookingNumber,
    this.bookingStatus,
    this.customerName,
  });

  bool get isBooked =>
      bookingNumber != null &&
      bookingStatus != null &&
      !['Cancelled', 'Rejected'].contains(bookingStatus);

  DateTime get dateTime => DateTime.tryParse(date) ?? DateTime.now();

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) =>
      AvailabilityModel(
        id: _parseInt(json['id']),
        vendorId: _parseInt(json['vendor_id']),
        date: json['date'] ?? '',
        isAvailable: json['is_available'] == 1 || json['is_available'] == true,
        notes: json['notes'],
        bookingNumber: json['booking_number'],
        bookingStatus: json['booking_status'],
        customerName: json['customer_name'],
      );

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
}

class BookedDateModel {
  final String weddingDate;
  final String bookingNumber;
  final String status;
  final String customerName;

  BookedDateModel({
    required this.weddingDate,
    required this.bookingNumber,
    required this.status,
    required this.customerName,
  });

  DateTime get dateTime => DateTime.tryParse(weddingDate) ?? DateTime.now();

  factory BookedDateModel.fromJson(Map<String, dynamic> json) =>
      BookedDateModel(
        weddingDate: json['wedding_date'] ?? '',
        bookingNumber: json['booking_number'] ?? '',
        status: json['status'] ?? '',
        customerName: json['customer_name'] ?? '',
      );
}
