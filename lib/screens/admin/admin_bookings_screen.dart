// lib/screens/admin/admin_bookings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import 'admin_shared.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<AdminProvider>(context, listen: false).loadBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final bookings = admin.bookings;

    return RefreshIndicator(
      onRefresh: admin.loadBookings,
      color: AppTheme.primary,
      child: _buildBody(admin, bookings),
    );
  }

  Widget _buildBody(AdminProvider admin, List<Map<String, dynamic>> bookings) {
    if (bookings.isEmpty && admin.isLoading) {
      return ListView(children: const [AdminLoading()]);
    }

    if (bookings.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AdminMessageBox(text: admin.error ?? 'No bookings recorded yet.'),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, i) {
        final b = bookings[i];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.08)),
            boxShadow: AppTheme.luxuryShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text((b['booking_number'] ?? 'Booking').toString(),
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w600,
                            color: AppTheme.textDark)),
                  ),
                  StatusBadge(status: (b['status'] ?? 'Pending').toString()),
                ],
              ),
              const SizedBox(height: 8),
              _line(Icons.person_outline, (b['customer_name'] ?? '').toString()),
              _line(Icons.storefront_outlined,
                  '${b['business_name'] ?? ''}  •  ${b['category_name'] ?? ''}'),
              _line(Icons.event_outlined, (b['wedding_date'] ?? '').toString()),

              const SizedBox(height: 10),
              Row(
                children: [
                  Text(formatCurrency(b['total_price']),
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.bold,
                          color: AppTheme.success)),
                  const Spacer(),
                  Text('Payment: ${b['payment_status'] ?? 'pending'}',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ),
        ],
      ),
    );
  }
}
