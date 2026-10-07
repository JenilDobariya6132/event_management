// lib/screens/vendor/vendor_bookings_screen.dart
// My Bookings screen for logged-in vendor displaying list of booking cards with filter tabs & tap to open details.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/vendor_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_provider.dart';
import 'vendor_booking_details_screen.dart';

class VendorBookingsScreen extends StatefulWidget {
  const VendorBookingsScreen({super.key});

  @override
  State<VendorBookingsScreen> createState() => _VendorBookingsScreenState();
}

class _VendorBookingsScreenState extends State<VendorBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static const _tabs = ['All', 'Pending', 'Accepted', 'Confirmed', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookings();
    });
  }

  Future<void> _loadBookings() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
    await vendorProvider.fetchVendorBookings(token: auth.token);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<VendorBookingModel> _filterBookings(List<VendorBookingModel> all, String tab) {
    if (tab == 'All') return all;
    return all.where((b) => b.bookingStatus.toLowerCase() == tab.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final vendorProvider = Provider.of<VendorProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'My Bookings',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: AppTheme.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
            tooltip: 'Refresh Bookings',
            onPressed: () => _loadBookings(),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.primary,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: vendorProvider.isBookingLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : TabBarView(
              controller: _tabCtrl,
              children: _tabs.map((tab) {
                final filtered = _filterBookings(vendorProvider.vendorBookings, tab);

                if (filtered.isEmpty) {
                  return _buildEmptyState(tab);
                }

                return RefreshIndicator(
                  onRefresh: _loadBookings,
                  color: AppTheme.primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _buildBookingCard(context, filtered[i], auth.token),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildBookingCard(BuildContext context, VendorBookingModel b, String? token) {
    final statusColor = _getStatusColor(b.bookingStatus);
    final statusIcon = _getStatusIcon(b.bookingStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.luxuryShadow,
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VendorBookingDetailsScreen(
                  bookingId: b.id,
                  initialBooking: b,
                ),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Booking #${b.bookingNumber}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark),
                    ),
                    if (b.isCustomPackage) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.amber.shade700, width: 0.5),
                        ),
                        child: Text(
                          'Custom Pkg',
                          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                        ),
                      ),
                    ],
                    const Spacer(),
                    _buildStatusChip(b.bookingStatus, statusColor),
                  ],
                ),
              ),

              // Booking Card Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer & Service Info
                    _buildInfoRow(Icons.person_outline_rounded, b.customerName, isTitle: true),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.event_seat_outlined, b.packageName),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.calendar_month_outlined, 'Wedding Date: ${b.weddingDate}'),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.location_on_outlined, b.venueLocation),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.people_outline_rounded, '${b.guestCount} Guests'),

                    const Divider(height: 24, thickness: 0.8),

                    // Amount & Payment Status Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Amount', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                            Text(
                              _currency.format(b.grandTotal),
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        _buildPaymentBadge(b.paymentStatus),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {bool isTitle = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: isTitle ? AppTheme.primary : AppTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: isTitle ? 14 : 12.5,
              fontWeight: isTitle ? FontWeight.w600 : FontWeight.normal,
              color: isTitle ? AppTheme.textDark : Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildPaymentBadge(String paymentStatus) {
    final isPaid = paymentStatus.toLowerCase() == 'paid' || paymentStatus.toLowerCase() == 'completed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? Colors.green.shade50 : Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isPaid ? Colors.green.shade300 : Colors.amber.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isPaid ? Icons.check_circle_outline : Icons.pending_actions, size: 13, color: isPaid ? Colors.green.shade700 : Colors.amber.shade800),
          const SizedBox(width: 4),
          Text(
            isPaid ? 'PAID' : 'PAYMENT PENDING',
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: isPaid ? Colors.green.shade700 : Colors.amber.shade900),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String tab) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_outlined, size: 64, color: AppTheme.textMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'No $tab Bookings',
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookings with "$tab" status will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadBookings,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Refresh List'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'confirmed':
        return Colors.green.shade700;
      case 'pending':
        return Colors.orange.shade800;
      case 'completed':
        return Colors.blue.shade700;
      case 'rejected':
      case 'cancelled':
        return Colors.red.shade700;
      default:
        return AppTheme.primary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Icons.thumb_up_alt_outlined;
      case 'confirmed':
        return Icons.verified_outlined;
      case 'pending':
        return Icons.hourglass_empty_rounded;
      case 'completed':
        return Icons.celebration_outlined;
      case 'rejected':
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }
}
