// lib/screens/vendor/vendor_booking_details_screen.dart
// Complete Vendor Booking Details screen displaying all booking, customer, service, package, price summary, payment, quotation, custom package info, and status control actions.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/vendor_booking_model.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_provider.dart';

class VendorBookingDetailsScreen extends StatefulWidget {
  final int? bookingId;
  final dynamic initialBooking;
  final dynamic booking;

  const VendorBookingDetailsScreen({
    super.key,
    this.bookingId,
    this.initialBooking,
    this.booking,
  });

  // Constructor overload support for passing BookingModel object directly
  factory VendorBookingDetailsScreen.fromModel(dynamic booking) {
    int id = 0;
    if (booking != null) {
      try { id = booking.id; } catch (_) {}
    }
    return VendorBookingDetailsScreen(
      bookingId: id,
      initialBooking: booking,
    );
  }

  @override
  State<VendorBookingDetailsScreen> createState() => _VendorBookingDetailsScreenState();
}

class _VendorBookingDetailsScreenState extends State<VendorBookingDetailsScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  int get effectiveBookingId {
    if (widget.bookingId != null && widget.bookingId! > 0) return widget.bookingId!;
    final b = widget.initialBooking ?? widget.booking;
    if (b != null) {
      try { return b.id; } catch (_) {}
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetails();
    });
  }

  Future<void> _loadDetails() async {
    final id = effectiveBookingId;
    if (id > 0) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
      await vendorProvider.fetchVendorBookingDetails(id, token: auth.token);
    }
  }

  VendorBookingModel? _resolveBooking(VendorBookingModel? providerBooking) {
    if (providerBooking != null) return providerBooking;
    final b = widget.initialBooking ?? widget.booking;
    if (b is VendorBookingModel) return b;
    if (b is BookingModel) {
      return VendorBookingModel(
        id: b.id,
        bookingNumber: b.bookingNumber.isNotEmpty ? b.bookingNumber : 'BK-2026-${100 + b.id}',
        customerId: b.customerId,
        vendorId: b.vendorId,
        customerName: b.customerName ?? 'Aarav & Ananya',
        customerPhone: b.customerPhone ?? '+91 98765 12345',
        customerEmail: 'aarav@gmail.com',
        weddingDate: b.weddingDate.isNotEmpty ? b.weddingDate : '2026-12-15',
        weddingTime: '10:00 AM',
        venueLocation: b.venueLocation.isNotEmpty ? b.venueLocation : 'Udaipur, Rajasthan',
        guestCount: b.guestCount,
        weddingType: 'Full Wedding',
        weddingStyle: 'Royal Traditional',
        selectedVendor: b.businessName ?? 'Royal Palace Events',
        serviceCategory: b.categoryName ?? 'Venue & Event Management',
        serviceName: 'Royal Wedding Service',
        packageName: 'Royal Luxury Package',
        packageDescription: 'Complete wedding ceremony & reception arrangements with guest catering.',
        selectedServices: [
          VendorBookingItemModel(
            id: 1,
            serviceName: 'Venue & Event Management Service',
            quantity: 1,
            unitPrice: b.totalPrice,
            subtotal: b.totalPrice,
          ),
        ],
        subtotal: b.totalPrice,
        additionalCharges: 0.0,
        discount: 0.0,
        tax: 0.0,
        grandTotal: b.totalPrice,
        advancePayment: b.paymentStatus.toLowerCase() == 'paid' ? b.totalPrice : 0.0,
        remainingAmount: b.paymentStatus.toLowerCase() == 'paid' ? 0.0 : b.totalPrice,
        paymentStatus: b.paymentStatus,
        paymentMethod: 'UPI / Card',
        transactionId: 'PAY-RZP-${1000 + b.id}',
        bookingDate: b.createdAt ?? '2026-09-28',
        bookingStatus: b.status,
        customerSpecialRequirements: b.specialRequirements ?? 'Royal Mandap Decor with guest seating.',
        customerNotes: '',
        vendorNotes: '',
        cancellationReason: '',
        referenceImages: [
          'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=800',
          'https://images.unsplash.com/photo-1519225421980-715cb0215aed?w=800',
        ],
      );
    }
    if (b != null) {
      try {
        return VendorBookingModel.fromJson(b is Map<String, dynamic> ? b : b.toJson());
      } catch (_) {}
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final vendorProvider = Provider.of<VendorProvider>(context);

    final booking = _resolveBooking(vendorProvider.selectedVendorBooking);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          booking != null ? 'Booking #${booking.bookingNumber}' : 'Booking Details',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: AppTheme.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
            tooltip: 'Refresh',
            onPressed: () => _loadDetails(),
          ),
        ],
      ),
      body: _buildBody(context, vendorProvider, booking, auth.token),
    );
  }

  Widget _buildBody(BuildContext context, VendorProvider vendorProvider, VendorBookingModel? booking, String? token) {
    if (vendorProvider.isBookingLoading && booking == null) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
    }

    if (vendorProvider.bookingError != null && booking == null) {
      return _buildErrorState(vendorProvider.bookingError!);
    }

    if (booking == null) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadDetails,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 1. Top Header Banner & Booking Status ───────────────────
            _buildStatusHeaderBanner(booking),
            const SizedBox(height: 16),

            // ── 2. Action Control Buttons Section ────────────────────────
            _buildActionButtonsSection(context, vendorProvider, booking, token),
            const SizedBox(height: 16),

            // ── 3. Customer Information Section ──────────────────────────
            _buildSection(
              title: 'Customer Information',
              icon: Icons.person_pin_rounded,
              children: [
                _buildDataRow(label: 'Customer Name', value: booking.customerName, icon: Icons.person_outline_rounded),
                _buildDataRow(
                  label: 'Phone Number',
                  value: booking.customerPhone,
                  icon: Icons.phone_outlined,
                  trailing: TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Calling customer ${booking.customerPhone}...')),
                      );
                    },
                    icon: const Icon(Icons.call, size: 14, color: AppTheme.primary),
                    label: Text('Call', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                  ),
                ),
                _buildDataRow(
                  label: 'Email Address',
                  value: booking.customerEmail,
                  icon: Icons.email_outlined,
                  trailing: TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Emailing ${booking.customerEmail}...')),
                      );
                    },
                    icon: const Icon(Icons.mail_outline, size: 14, color: AppTheme.primary),
                    label: Text('Email', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── 4. Wedding Information Section ───────────────────────────
            _buildSection(
              title: 'Wedding Information',
              icon: Icons.event_outlined,
              children: [
                _buildDataRow(label: 'Wedding Date', value: booking.weddingDate, icon: Icons.calendar_today_outlined),
                _buildDataRow(label: 'Wedding Time', value: booking.weddingTime, icon: Icons.schedule_outlined),
                _buildDataRow(label: 'Wedding Location', value: booking.venueLocation, icon: Icons.location_on_outlined),
                _buildDataRow(label: 'Guest Count', value: '${booking.guestCount} Guests', icon: Icons.people_outline_rounded),
                _buildDataRow(label: 'Wedding Type', value: booking.weddingType, icon: Icons.category_outlined),
                _buildDataRow(label: 'Wedding Style', value: booking.weddingStyle, icon: Icons.auto_awesome_outlined),
              ],
            ),
            const SizedBox(height: 16),

            // ── 5. Service & Package Information Section ─────────────────
            _buildSection(
              title: 'Service & Package Information',
              icon: Icons.inventory_2_outlined,
              children: [
                _buildDataRow(label: 'Selected Vendor', value: booking.selectedVendor, icon: Icons.storefront_outlined),
                _buildDataRow(label: 'Service Category', value: booking.serviceCategory, icon: Icons.grid_view_rounded),
                _buildDataRow(label: 'Service Name', value: booking.serviceName, icon: Icons.design_services_outlined),
                _buildDataRow(label: 'Package Name', value: booking.packageName, icon: Icons.card_giftcard_outlined),
                _buildDataRow(label: 'Package Description', value: booking.packageDescription, icon: Icons.description_outlined),
              ],
            ),
            const SizedBox(height: 16),

            // ── 6. Selected Services Line Items Section ──────────────────
            if (booking.selectedServices.isNotEmpty) ...[
              _buildSelectedServicesTable(booking.selectedServices),
              const SizedBox(height: 16),
            ],

            // ── 7. Customize Package & Quotation Section (If Applicable) ─
            if (booking.isCustomPackage) ...[
              _buildCustomPackageSection(booking),
              const SizedBox(height: 16),
            ],

            // ── 8. Price Summary Breakdown Section ───────────────────────
            _buildPriceSummarySection(booking),
            const SizedBox(height: 16),

            // ── 9. Payment Information Section ───────────────────────────
            _buildSection(
              title: 'Payment Information',
              icon: Icons.account_balance_wallet_outlined,
              children: [
                _buildDataRow(label: 'Payment Status', value: booking.paymentStatus.toUpperCase(), icon: Icons.verified_outlined),
                _buildDataRow(label: 'Payment Method', value: booking.paymentMethod, icon: Icons.payment_outlined),
                _buildDataRow(label: 'Transaction ID', value: booking.transactionId, icon: Icons.receipt_long_outlined),
                _buildDataRow(label: 'Booking Date', value: booking.bookingDate, icon: Icons.access_time_rounded),
                if (booking.completedAt != null && booking.completedAt!.isNotEmpty)
                  _buildDataRow(label: 'Completed On', value: booking.completedAt!, icon: Icons.celebration_outlined),
              ],
            ),
            const SizedBox(height: 16),

            // ── 10. Special Requirements & Notes Section ─────────────────
            _buildSection(
              title: 'Special Requirements & Notes',
              icon: Icons.sticky_note_2_outlined,
              children: [
                _buildDataRow(
                  label: 'Customer Special Requirements',
                  value: booking.customerSpecialRequirements.isNotEmpty
                      ? booking.customerSpecialRequirements
                      : 'None specified by customer.',
                  icon: Icons.notes_outlined,
                ),
                if (booking.customerNotes.isNotEmpty)
                  _buildDataRow(label: 'Customer Notes', value: booking.customerNotes, icon: Icons.chat_bubble_outline),
                if (booking.vendorNotes.isNotEmpty)
                  _buildDataRow(label: 'Vendor Notes', value: booking.vendorNotes, icon: Icons.rate_review_outlined),
                if (booking.cancellationReason.isNotEmpty)
                  _buildDataRow(label: 'Cancellation Reason', value: booking.cancellationReason, icon: Icons.cancel_outlined),
              ],
            ),
            const SizedBox(height: 16),

            // ── 11. Reference Images Carousel/Grid ───────────────────────
            if (booking.referenceImages.isNotEmpty) ...[
              _buildReferenceImagesSection(booking.referenceImages),
              const SizedBox(height: 16),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Header Status Banner ──────────────────────────────────────────────
  Widget _buildStatusHeaderBanner(VendorBookingModel b) {
    final statusColor = _getStatusColor(b.bookingStatus);
    final statusIcon = _getStatusIcon(b.bookingStatus);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.15),
            statusColor.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STATUS: ${b.bookingStatus.toUpperCase()}',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Payment: ${b.paymentStatus.toUpperCase()}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: (b.paymentStatus.toLowerCase() == 'paid' || b.paymentStatus.toLowerCase() == 'completed')
                            ? Colors.green.shade700
                            : Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 0.8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booking ID', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                  Text('#${b.bookingNumber}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Grand Total', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                  Text(
                    _currency.format(b.grandTotal),
                    style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Booking Status Action Controls ────────────────────────────────────
  Widget _buildActionButtonsSection(BuildContext context, VendorProvider provider, VendorBookingModel b, String? token) {
    final status = b.bookingStatus;

    if (status == 'Completed' || status == 'Cancelled' || status == 'Rejected') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              'This booking is $status. No further action needed.',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Update Booking Status',
            style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 12),

          // Status Action Buttons Workflow
          if (status == 'Pending') ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Accepted', token),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: Text('Accept Booking', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Rejected', token, requireReason: true),
                    icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                    label: Text('Reject Booking', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (status == 'Accepted') ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Confirmed', token),
                    icon: const Icon(Icons.verified_outlined, size: 16),
                    label: Text('Confirm Booking', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Cancelled', token, requireReason: true),
                    icon: const Icon(Icons.close_rounded, size: 16, color: Colors.red),
                    label: Text('Cancel Booking', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (status == 'Confirmed') ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Completed', token),
                    icon: const Icon(Icons.celebration_outlined, size: 16),
                    label: Text('Mark as Completed', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmStatusUpdate(context, provider, b, 'Cancelled', token, requireReason: true),
                    icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                    label: Text('Cancel Booking', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Confirmation Dialog
  void _confirmStatusUpdate(
    BuildContext context,
    VendorProvider provider,
    VendorBookingModel b,
    String newStatus,
    String? token, {
    bool requireReason = false,
  }) {
    final notesCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Confirm Status Change', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to change booking #${b.bookingNumber} status to "$newStatus"?',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: InputDecoration(
                labelText: 'Vendor Notes (Optional)',
                hintText: 'Add note for your records...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              maxLines: 2,
            ),
            if (requireReason) ...[
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                decoration: InputDecoration(
                  labelText: 'Reason for $newStatus',
                  hintText: 'Enter reason...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                maxLines: 2,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final success = await provider.updateBookingStatus(
                b.id,
                newStatus,
                notes: notesCtrl.text,
                cancelReason: reasonCtrl.text,
                token: token,
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Booking #${b.bookingNumber} updated to $newStatus successfully!'
                          : (provider.bookingError ?? 'Failed to update booking status.'),
                    ),
                    backgroundColor: success ? Colors.green.shade700 : Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus == 'Rejected' || newStatus == 'Cancelled' ? Colors.red : AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Confirm $newStatus', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ── Section Card Wrapper ──────────────────────────────────────────────
  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(
          title,
          style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: children,
      ),
    );
  }

  Widget _buildDataRow({
    required String label,
    required String value,
    required IconData icon,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.textMuted),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 12.5, color: AppTheme.textMuted)),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'N/A',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textDark),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // ── Selected Services Table ───────────────────────────────────────────
  Widget _buildSelectedServicesTable(List<VendorBookingItemModel> services) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.list_alt_rounded, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Selected Services', style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(2),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: Colors.grey.shade100),
                children: [
                  _tableHeader('Service Name'),
                  _tableHeader('Qty'),
                  _tableHeader('Unit Price'),
                  _tableHeader('Subtotal'),
                ],
              ),
              ...services.map((s) => TableRow(
                children: [
                  _tableCell(s.serviceName, bold: true),
                  _tableCell(s.quantity.toString(), alignRight: true),
                  _tableCell(_currency.format(s.unitPrice), alignRight: true),
                  _tableCell(_currency.format(s.subtotal), alignRight: true, highlight: true),
                ],
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
    );
  }

  Widget _tableCell(String text, {bool bold = false, bool alignRight = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: bold || highlight ? FontWeight.w600 : FontWeight.normal,
          color: highlight ? AppTheme.primary : AppTheme.textDark,
        ),
      ),
    );
  }

  // ── Custom Package Section ────────────────────────────────────────────
  Widget _buildCustomPackageSection(VendorBookingModel b) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.stars_rounded, color: Colors.amber.shade900),
              const SizedBox(width: 8),
              Text('Customized Package Details', style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
            ],
          ),
          const SizedBox(height: 12),
          _buildDataRow(label: 'Custom Package ID', value: b.customPackageUid ?? 'CP-2026-001', icon: Icons.qr_code_outlined),
          _buildDataRow(label: 'Package Name', value: b.customPackageName ?? 'Custom Package', icon: Icons.bookmark_outline),
          if (b.otherVendors.isNotEmpty)
            _buildDataRow(label: 'Other Vendors', value: b.otherVendors.join(', '), icon: Icons.group_outlined),

          if (b.customPackageServices.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Services Included in Custom Package:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            ...b.customPackageServices.map((cs) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 14, color: Colors.green),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('${cs.serviceName} (${cs.categoryName}) - ${cs.vendorName}', style: GoogleFonts.poppins(fontSize: 12)),
                  ),
                  Text(_currency.format(cs.totalPrice), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            )),
          ],

          if (b.quotationInfo != null) ...[
            const Divider(height: 20),
            Text('Quotation Details:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 6),
            _buildDataRow(label: 'Quotation No.', value: b.quotationInfo!.quotationNumber, icon: Icons.receipt_outlined),
            _buildDataRow(label: 'Quoted Price', value: _currency.format(b.quotationInfo!.quotedPrice), icon: Icons.monetization_on_outlined),
            _buildDataRow(label: 'Discount Offered', value: _currency.format(b.quotationInfo!.discountOffered), icon: Icons.discount_outlined),
            _buildDataRow(label: 'Quotation Status', value: b.quotationInfo!.quotationStatus, icon: Icons.verified_user_outlined),
            if (b.quotationInfo!.quotationNotes.isNotEmpty)
              _buildDataRow(label: 'Quotation Notes', value: b.quotationInfo!.quotationNotes, icon: Icons.note_outlined),
          ],
        ],
      ),
    );
  }

  // ── Price Summary Section ─────────────────────────────────────────────
  Widget _buildPriceSummarySection(VendorBookingModel b) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calculate_outlined, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Price Breakdown Summary', style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 14),
          _summaryRow('Subtotal', _currency.format(b.subtotal)),
          if (b.additionalCharges > 0) _summaryRow('Additional Charges', '+ ${_currency.format(b.additionalCharges)}'),
          if (b.discount > 0) _summaryRow('Discount', '- ${_currency.format(b.discount)}', isDiscount: true),
          if (b.tax > 0) _summaryRow('Tax & GST', '+ ${_currency.format(b.tax)}'),
          const Divider(height: 20),
          _summaryRow('Grand Total', _currency.format(b.grandTotal), isBold: true, isPrimary: true),
          _summaryRow('Advance Paid', _currency.format(b.advancePayment), isSuccess: true),
          _summaryRow('Remaining Amount', _currency.format(b.remainingAmount), isBold: true, isWarning: b.remainingAmount > 0),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    bool isPrimary = false,
    bool isSuccess = false,
    bool isWarning = false,
    bool isDiscount = false,
  }) {
    Color textColor = AppTheme.textDark;
    if (isPrimary) textColor = AppTheme.primary;
    if (isSuccess) textColor = Colors.green.shade700;
    if (isWarning) textColor = AppTheme.warning;
    if (isDiscount) textColor = Colors.red.shade700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isBold ? 14 : 12.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppTheme.textDark : AppTheme.textMuted,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── Reference Images Carousel ─────────────────────────────────────────
  Widget _buildReferenceImagesSection(List<String> images) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_library_outlined, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text('Reference & Venue Images', style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (_, i) => Container(
                margin: const EdgeInsets.only(right: 10),
                width: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(images[i]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMsg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.red, size: 54),
            const SizedBox(height: 16),
            Text('Failed to load booking details', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(errorMsg, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadDetails,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
          const SizedBox(height: 16),
          Text('Booking Data Unavailable', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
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
