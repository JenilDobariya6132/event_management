// lib/screens/vendor/vendor_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'vendor_profile_screen.dart';
import 'vendor_services_screen.dart';
import 'vendor_packages_screen.dart';
import 'vendor_availability_screen.dart';
import 'vendor_earnings_screen.dart';
import 'vendor_reviews_screen.dart';
import 'vendor_login_screen.dart';

class VendorSettingsScreen extends StatelessWidget {
  const VendorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final profile = provider.vendorProfile;
    final businessName = profile?['business_name']?.toString() ?? 'Wedding Vendor';
    final category = profile?['category_name']?.toString() ?? 'Service Provider';
    final status = profile?['status']?.toString() ?? 'Pending';
    final logoUrl = profile?['logo_url']?.toString();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Vendor Settings',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Vendor Profile Quick Card
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VendorProfileScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2C3E2E), Color(0xFF1E2B1F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFFD4AF37),
                      backgroundImage: (logoUrl != null && logoUrl.isNotEmpty)
                          ? NetworkImage(logoUrl)
                          : null,
                      child: (logoUrl == null || logoUrl.isEmpty)
                          ? Text(
                              businessName.isNotEmpty ? businessName[0].toUpperCase() : 'V',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            businessName,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            category,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFFD4AF37),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: status.toLowerCase() == 'approved' ? Colors.green : Colors.amber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Status: $status',
                                style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Business Operations Section
            _buildSectionHeader('Business Management'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _buildTile(
                    context,
                    icon: Icons.design_services,
                    title: 'Services & Pricing',
                    subtitle: 'Manage offered services, packages & starting rates',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorServicesScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.inventory_2_rounded,
                    title: 'Custom Packages',
                    subtitle: 'Create & structure bundled wedding packages',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorPackagesScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.calendar_month_rounded,
                    title: 'Availability Calendar',
                    subtitle: 'Block out dates and set date-wise pricing',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorAvailabilityScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Earnings & Payouts',
                    subtitle: 'Track revenues, commission & request bank payouts',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorEarningsScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.star_rate_rounded,
                    title: 'Customer Reviews',
                    subtitle: 'View rating breakdown & reply to client reviews',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorReviewsScreen()),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Account & Preferences Section
            _buildSectionHeader('Account & Preferences'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _buildTile(
                    context,
                    icon: Icons.person_outline,
                    title: 'Edit Business Profile',
                    subtitle: 'Update address, phone number & description',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorProfileScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.support_agent_rounded,
                    title: 'Help & Admin Support',
                    subtitle: 'Contact support team for dispute resolution',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _buildTile(
                    context,
                    icon: Icons.logout,
                    title: 'Logout Account',
                    subtitle: 'Sign out of vendor portal',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppTheme.primary,
    Color textColor = AppTheme.textDark,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: textColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout Vendor Account?', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to log out from your vendor dashboard?', style: GoogleFonts.inter()),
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
