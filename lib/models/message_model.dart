// lib/models/message_model.dart

class MessageModel {
  final int id;
  final int senderId;
  final int receiverId;
  final int vendorId;
  final int? bookingId;
  final int? quotationId;
  final String message;
  final String? attachmentUrl;
  final bool isRead;
  final String? createdAt;
  final String? senderName;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.vendorId,
    this.bookingId,
    this.quotationId,
    required this.message,
    this.attachmentUrl,
    required this.isRead,
    this.createdAt,
    this.senderName,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: _parseInt(json['id']),
    senderId: _parseInt(json['sender_id']),
    receiverId: _parseInt(json['receiver_id']),
    vendorId: _parseInt(json['vendor_id']),
    bookingId: json['booking_id'] != null ? _parseInt(json['booking_id']) : null,
    quotationId: json['quotation_id'] != null ? _parseInt(json['quotation_id']) : null,
    message: json['message'] ?? '',
    attachmentUrl: json['attachment_url'],
    isRead: json['is_read'] == 1 || json['is_read'] == true,
    createdAt: json['created_at'],
    senderName: json['sender_name'],
  );

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
}

class ConversationModel {
  final int partnerId;
  final String partnerName;
  final String? partnerImage;
  final String? lastMessage;
  final String? lastTime;
  final int unreadCount;

  ConversationModel({
    required this.partnerId,
    required this.partnerName,
    this.partnerImage,
    this.lastMessage,
    this.lastTime,
    required this.unreadCount,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        partnerId: json['partner_id'] != null
            ? (json['partner_id'] is int ? json['partner_id'] : int.tryParse(json['partner_id'].toString()) ?? 0)
            : (json['vendor_id'] != null ? (json['vendor_id'] is int ? json['vendor_id'] : int.tryParse(json['vendor_id'].toString()) ?? 0) : 0),
        partnerName: json['partner_name'] ?? json['business_name'] ?? '',
        partnerImage: json['partner_image'] ?? json['vendor_image'],
        lastMessage: json['last_message'],
        lastTime: json['last_time'],
        unreadCount: json['unread_count'] != null
            ? (json['unread_count'] is int ? json['unread_count'] : int.tryParse(json['unread_count'].toString()) ?? 0)
            : 0,
      );
}
