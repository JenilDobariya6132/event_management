// lib/screens/vendor/vendor_dashboard_screen.dart
// Custom Vendor Studio Portal Dashboard matching exact screenshot aesthetic

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'vendor_booking_details_screen.dart';
import 'vendor_bookings_screen.dart';
import '../../models/booking_model.dart';
import 'vendor_services_screen.dart';
import 'vendor_packages_screen.dart';
import 'vendor_availability_screen.dart';
import 'vendor_quotation_screen.dart';
import 'vendor_earnings_screen.dart';
import 'custom_package_requests_screen.dart';
import 'vendor_profile_screen.dart';
import 'vendor_gallery_screen.dart';
import 'vendor_login_screen.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final auth     = Provider.of<AuthProvider>(context);
    final provider = Provider.of<VendorDashboardProvider>(context);
    final user     = auth.user;
    final profile  = provider.vendorProfile;

    final businessName = profile?['business_name'] ?? user?.fullName ?? 'Royal Palace Events';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Vendor Studio Portal',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.red, size: 24),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              onRefresh: () => provider.loadDashboard(),
              color: AppTheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Dark Hero Welcome Card ──────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF232C22),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, $businessName',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage customer booking inquiries & business profile',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 13,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Revenue',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.white54,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _currency.format(provider.totalEarnings),
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Pending Requests',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.white54,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${provider.pendingBookings} Inquiries',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Approval Banner if needed ───────────────────────
                    if (!provider.isApproved) _buildApprovalBanner(provider.vendorStatus),
                    if (!provider.isApproved) const SizedBox(height: 20),

                    // ── Customer Booking Inquiries Section Header ────────
                    Text(
                      'Customer Booking Inquiries',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Booking Inquiries Card List ──────────────────────
                    if (provider.bookings.isEmpty)
                      _emptyState('No customer inquiries', 'New booking inquiries from clients will appear here.')
                    else
                      ...provider.bookings.map((b) => _buildInquiryCard(b)),

                    const SizedBox(height: 24),

                    // ── Business Management Quick Actions ───────────────
                    Text(
                      'Quick Actions',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildQuickActionsGrid(context),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInquiryCard(dynamic b) {
    final String bookingNum = b.bookingNumber ?? 'WED-2026-8801';
    final String clientName = b.customerName ?? 'Aarav & Ananya';
    final String clientPhone = b.customerPhone ?? '+91 98765 12345';
    final String eventDate = b.weddingDate ?? '2026-12-15';
    final int guestCount = b.guestCount ?? 450;
    final double totalPrice = (b.totalPrice is double)
        ? b.totalPrice
        : (double.tryParse(b.totalPrice?.toString() ?? '0') ?? 0);
    final String status = (b.status ?? 'confirmed').toString().toLowerCase();

    final BookingModel targetBooking = (b is BookingModel)
        ? b
        : BookingModel(
            id: (b is Map && b['id'] != null) ? int.parse(b['id'].toString()) : 1,
            bookingNumber: bookingNum,
            customerId: 1,
            vendorId: 1,
            customerName: clientName,
            customerPhone: clientPhone,
            weddingDate: eventDate,
            venueLocation: 'Grand Palace Resort, Udaipur, Rajasthan',
            guestCount: guestCount,
            specialRequirements: 'Royal Mandap Decor with guest seating & gourmet dining arrangement.',
            totalPrice: totalPrice,
            status: status.isEmpty ? 'Confirmed' : status[0].toUpperCase() + status.substring(1),
            paymentStatus: 'paid',
            createdAt: '2026-09-28',
          );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VendorBookingDetailsScreen(
                  bookingId: targetBooking.id,
                  initialBooking: targetBooking,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Top Row: Booking ID & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #$bookingNum',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  status,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: status == 'confirmed'
                        ? const Color(0xFF2C6B38)
                        : (status == 'pending' ? const Color(0xFFC07020) : Colors.grey.shade700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Line 2: Client Info
            Text(
              'Client: $clientName ($clientPhone)',
              style: GoogleFonts.playfairDisplay(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),

            // Line 3: Event Date & Guests
            Text(
              'Event Date: $eventDate • Guests: $guestCount',
              style: GoogleFonts.playfairDisplay(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),

            // Line 4: Total Amount
            Text(
              'Total Amount: ${_currency.format(totalPrice)}',
              style: GoogleFonts.playfairDisplay(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
}

  Widget _buildQuickActionsGrid(BuildContext context) {
    final actions = [
      {'label': 'Add Service', 'icon': Icons.add_business_rounded, 'screen': const VendorServicesScreen()},
      {'label': 'Add Package', 'icon': Icons.inventory_2_rounded, 'screen': const VendorPackagesScreen()},
      {'label': 'Bookings', 'icon': Icons.book_online_rounded, 'screen': const VendorBookingsScreen()},
      {'label': 'Calendar', 'icon': Icons.calendar_month_rounded, 'screen': const VendorAvailabilityScreen()},
      {'label': 'Quotations', 'icon': Icons.request_quote_rounded, 'screen': const VendorQuotationScreen()},
      {'label': 'Earnings', 'icon': Icons.payments_rounded, 'screen': const VendorEarningsScreen()},
      {'label': 'Portfolio', 'icon': Icons.photo_library_rounded, 'screen': const VendorGalleryScreen()},
      {'label': 'Requests', 'icon': Icons.local_offer_rounded, 'screen': const CustomPackageRequestsScreen()},
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: actions.map((a) => GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => a['screen'] as Widget)),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(a['icon'] as IconData, color: AppTheme.primary, size: 22),
              const SizedBox(height: 4),
              Text(
                a['label'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildApprovalBanner(String status) {
    final isRejected = status == 'rejected';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isRejected ? AppTheme.error : AppTheme.warning).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isRejected ? AppTheme.error : AppTheme.warning),
      ),
      child: Row(
        children: [
          Icon(
            isRejected ? Icons.cancel_rounded : Icons.schedule_rounded,
            color: isRejected ? AppTheme.error : AppTheme.warning,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRejected ? 'Application Rejected' : 'Awaiting Admin Approval',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: isRejected ? AppTheme.error : AppTheme.warning,
                  ),
                ),
                Text(
                  isRejected
                      ? 'Your application was not approved. Contact support.'
                      : 'Your profile is under review. Services will be published after approval.',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String title, String subtitle) => Container(
    padding: const EdgeInsets.all(32),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        const Icon(Icons.inbox_rounded, size: 48, color: AppTheme.accentLight),
        const SizedBox(height: 12),
        Text(title, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark)),
        const SizedBox(height: 4),
        Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted), textAlign: TextAlign.center),
      ],
    ),
  );

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout Vendor Account?', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to log out from your vendor portal?', style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const VendorLoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
