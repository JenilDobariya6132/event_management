// lib/screens/vendor/vendor_main_screen.dart
// Bottom navigation shell for all vendor screens

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'vendor_dashboard_screen.dart';
import 'vendor_bookings_screen.dart';
import 'vendor_quotation_screen.dart';
import 'vendor_notifications_screen.dart';
import 'vendor_settings_screen.dart';

class VendorMainScreen extends StatefulWidget {
  const VendorMainScreen({super.key});

  @override
  State<VendorMainScreen> createState() => _VendorMainScreenState();
}

class _VendorMainScreenState extends State<VendorMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VendorDashboardProvider>(context, listen: false).loadDashboard();
    });
  }

  final List<Widget> _screens = [
    const VendorDashboardScreen(),
    const VendorBookingsScreen(),
    const VendorQuotationScreen(),
    const VendorNotificationsScreen(),
    const VendorSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          boxShadow: [BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.12),
            blurRadius: 16, offset: const Offset(0, -4),
          )],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.dashboard_rounded, 'Dashboard'),
                _navItemBadge(1, Icons.book_online_rounded, 'Bookings', provider.pendingBookings),
                _navItemBadge(2, Icons.request_quote_rounded, 'Quotes', provider.sentQuotations),
                _navItemBadge(3, Icons.notifications_rounded, 'Alerts', 0),
                _navItem(4, Icons.settings_rounded, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? AppTheme.primary : AppTheme.textMuted, size: 24),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(
              fontSize: 10, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppTheme.primary : AppTheme.textMuted,
            )),
          ],
        ),
      ),
    );
  }

  Widget _navItemBadge(int index, IconData icon, String label, int badge) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _navItem(index, icon, label),
        if (badge > 0)
          Positioned(
            right: 4, top: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle),
              child: Text('$badge',
                  style: GoogleFonts.poppins(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
      ],
    );
  }
}
