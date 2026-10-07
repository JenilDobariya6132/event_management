// lib/screens/vendor_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/booking_model.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import 'login_screen.dart';
import 'vendor/vendor_booking_details_screen.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookingProvider>(context, listen: false).fetchBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bookingProvider = Provider.of<BookingProvider>(context);
    final user = authProvider.user;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    // Default sample items matching exact layout when empty
    final demoInquiries = [
      BookingModel(
        id: 101,
        bookingNumber: 'WED-2026-8801',
        customerId: 1,
        vendorId: 1,
        businessName: 'The Oberoi Udaivilas Royal Palace',
        categoryName: 'Venues & Resorts',
        customerName: 'Aarav & Ananya',
        customerPhone: '+91 98765 12345',
        weddingDate: '2026-12-15',
        venueLocation: 'Lake Pichola Shore, Udaipur, Rajasthan',
        guestCount: 450,
        totalPrice: 1600000.0,
        status: 'confirmed',
        paymentStatus: 'paid',
        specialRequirements: 'Royal Mandap Lawn, Boat Entry Dock, Mewari Banquet & Luxury Catering',
        createdAt: '2026-09-01',
      ),
      BookingModel(
        id: 102,
        bookingNumber: 'WED-2026-8802',
        customerId: 1,
        vendorId: 9,
        businessName: 'Narmada Tent City 1 Luxury Resort',
        categoryName: 'Destination Resorts',
        customerName: 'Aarav & Ananya',
        customerPhone: '+91 98765 12345',
        weddingDate: '2026-12-12',
        venueLocation: 'Kevadia, Narmada District, Gujarat',
        guestCount: 300,
        totalPrice: 450000.0,
        status: 'confirmed',
        paymentStatus: 'partial',
        specialRequirements: 'Riverfront Mandap, 50 Luxury Tents & Sangeet Stage Arrangement',
        createdAt: '2026-09-03',
      ),
    ];

    double totalEarnings = 0;
    int pendingCount = 0;

    final displayList = bookingProvider.bookings.isNotEmpty ? bookingProvider.bookings : demoInquiries;

    for (var b in displayList) {
      if (b.status.toLowerCase() == 'confirmed' || b.status.toLowerCase() == 'completed' || b.status.toLowerCase() == 'paid') {
        totalEarnings += b.totalPrice;
      }
      if (b.status.toLowerCase() == 'pending') {
        pendingCount++;
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: Text(
          "Vendor Studio Portal",
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded, color: AppTheme.error, size: 24),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Business Welcome Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.luxuryShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome, ${user?.fullName ?? 'Jenil Dobariya'}",
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Manage customer booking inquiries & business profile",
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 13,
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
                            "Total Revenue",
                            style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currencyFormatter.format(totalEarnings),
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Pending Requests",
                            style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "$pendingCount Inquiries",
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Customer Booking Inquiries",
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  "Tap to view details",
                  style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Inquiries List with Clickable InkWell
            bookingProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayList.length,
                    itemBuilder: (context, index) {
                      final b = displayList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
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
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Booking #${b.bookingNumber}",
                                        style: GoogleFonts.playfairDisplay(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: AppTheme.textDark,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            b.status.toLowerCase(),
                                            style: GoogleFonts.playfairDisplay(
                                              fontSize: 13,
                                              color: AppTheme.textDark.withValues(alpha: 0.8),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.textMuted),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Client: ${b.customerName ?? 'Aarav & Ananya'} (${b.customerPhone ?? '+91 98765 12345'})",
                                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark.withValues(alpha: 0.85)),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    "Event Date: ${b.weddingDate} • Guests: ${b.guestCount}",
                                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark.withValues(alpha: 0.85)),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Total Amount: ",
                                            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                                          ),
                                          Text(
                                            currencyFormatter.format(b.totalPrice),
                                            style: GoogleFonts.playfairDisplay(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.textDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "View Full Details >",
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
