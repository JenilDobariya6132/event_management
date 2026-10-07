// lib/screens/vendor/vendor_notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';

class VendorNotificationsScreen extends StatefulWidget {
  const VendorNotificationsScreen({Key? key}) : super(key: const Key('vendor_notifications_screen'));

  @override
  State<VendorNotificationsScreen> createState() => _VendorNotificationsScreenState();
}

class _VendorNotificationsScreenState extends State<VendorNotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'title': 'New Booking Request Received!',
      'message': 'Rajesh & Priya requested a booking for Grand Royal Hall on Dec 12, 2026.',
      'time': DateTime.now().subtract(const Duration(minutes: 25)),
      'type': 'booking',
      'isRead': false,
    },
    {
      'id': '2',
      'title': 'Custom Quotation Accepted',
      'message': 'Customer accepted your quotation #QT-2026-089 for ₹1,85,000. Advance payment confirmed.',
      'time': DateTime.now().subtract(const Duration(hours: 3)),
      'type': 'quote',
      'isRead': false,
    },
    {
      'id': '3',
      'title': '5-Star Review Received ⭐⭐⭐⭐⭐',
      'message': 'Ananya Sharma left a glowing review: "Outstanding decoration service for our sangeet!"',
      'time': DateTime.now().subtract(const Duration(hours: 18)),
      'type': 'review',
      'isRead': true,
    },
    {
      'id': '4',
      'title': 'Payout Processed Successfully',
      'message': '₹45,000 has been transferred to your registered bank account ending in *4892.',
      'time': DateTime.now().subtract(const Duration(days: 1)),
      'type': 'payment',
      'isRead': true,
    },
    {
      'id': '5',
      'title': 'Vendor Account Verified',
      'message': 'Congratulations! Admin has verified your business documents. Status is now APPROVED.',
      'time': DateTime.now().subtract(const Duration(days: 3)),
      'type': 'system',
      'isRead': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n['isRead']).length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications & Alerts',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimaryColor,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                setState(() {
                  for (var n in _notifications) {
                    n['isRead'] = true;
                  }
                });
              },
              child: Text(
                'Mark all read',
                style: GoogleFonts.inter(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'No notifications yet',
                    style: GoogleFonts.inter(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final item = _notifications[index];
                return _buildNotificationCard(item);
              },
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final bool isRead = item['isRead'];
    final DateTime time = item['time'];
    final DateFormat timeFormat = DateFormat('hh:mm a · MMM dd');

    return Dismissible(
      key: Key(item['id']),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        setState(() {
          _notifications.removeWhere((n) => n['id'] == item['id']);
        });
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFF7F5EE),
          borderRadius: BorderRadius.circular(14),
          border: isRead
              ? Border.all(color: Colors.grey.shade200)
              : Border.all(color: AppTheme.primaryColor.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getNotificationColor(item['type']).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getNotificationIcon(item['type']),
                color: _getNotificationColor(item['type']),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item['title'],
                          style: GoogleFonts.inter(
                            fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['message'],
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    timeFormat.format(time),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'booking':
        return Icons.calendar_today_rounded;
      case 'quote':
        return Icons.request_quote_rounded;
      case 'review':
        return Icons.star_rounded;
      case 'payment':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'booking':
        return AppTheme.primaryColor;
      case 'quote':
        return Colors.blue.shade700;
      case 'review':
        return const Color(0xFFD4AF37);
      case 'payment':
        return Colors.green.shade700;
      default:
        return Colors.purple.shade700;
    }
  }
}
