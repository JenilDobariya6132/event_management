// lib/screens/vendor/vendor_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'vendor_login_screen.dart';

class VendorProfileScreen extends StatefulWidget {
  const VendorProfileScreen({super.key});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _businessNameController;
  late TextEditingController _ownerNameController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _experienceController;
  late TextEditingController _startingPriceController;
  late TextEditingController _descriptionController;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<VendorDashboardProvider>(context, listen: false).vendorProfile;

    _businessNameController = TextEditingController(text: profile?['business_name']?.toString() ?? '');
    _ownerNameController = TextEditingController(text: profile?['owner_name']?.toString() ?? '');
    _phoneController = TextEditingController(text: profile?['phone']?.toString() ?? '');
    _cityController = TextEditingController(text: profile?['city']?.toString() ?? '');
    _addressController = TextEditingController(text: profile?['address']?.toString() ?? '');
    _experienceController = TextEditingController(text: profile?['experience_years']?.toString() ?? '1');
    _startingPriceController = TextEditingController(text: profile?['starting_price']?.toString() ?? '0');
    _descriptionController = TextEditingController(text: profile?['description']?.toString() ?? '');
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _experienceController.dispose();
    _startingPriceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final profile = provider.vendorProfile;
    final businessName = profile?['business_name']?.toString() ?? 'Vendor Business';
    final category = profile?['category_name']?.toString() ?? 'Wedding Service';
    final status = profile?['status']?.toString() ?? 'Pending';
    final logoUrl = profile?['logo_url']?.toString();
    final docUrl = profile?['document_url']?.toString();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Business Profile',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit, color: AppTheme.primary),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Status & Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2C3E2E), Color(0xFF1E2B1F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: const Color(0xFFD4AF37),
                        child: CircleAvatar(
                          radius: 41,
                          backgroundImage: (logoUrl != null && logoUrl.isNotEmpty)
                              ? NetworkImage(logoUrl)
                              : null,
                          backgroundColor: Colors.white,
                          child: (logoUrl == null || logoUrl.isEmpty)
                              ? Text(
                                  businessName.isNotEmpty ? businessName[0].toUpperCase() : 'V',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primary,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD4AF37),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.verified, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    businessName,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFFD4AF37),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Verification Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getStatusIcon(status), color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Status: ${status.toUpperCase()}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Profile Details Form
            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Information',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const Divider(height: 24),

                    _buildTextField(
                      controller: _businessNameController,
                      label: 'Business Name',
                      icon: Icons.store,
                      enabled: _isEditing,
                    ),
                    _buildTextField(
                      controller: _ownerNameController,
                      label: 'Owner Name',
                      icon: Icons.person,
                      enabled: _isEditing,
                    ),
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      enabled: _isEditing,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _cityController,
                            label: 'City',
                            icon: Icons.location_city,
                            enabled: _isEditing,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _experienceController,
                            label: 'Experience (Years)',
                            icon: Icons.workspace_premium,
                            keyboardType: TextInputType.number,
                            enabled: _isEditing,
                          ),
                        ),
                      ],
                    ),
                    _buildTextField(
                      controller: _addressController,
                      label: 'Full Address',
                      icon: Icons.map,
                      enabled: _isEditing,
                    ),
                    _buildTextField(
                      controller: _startingPriceController,
                      label: 'Starting Price (₹)',
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      enabled: _isEditing,
                    ),
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Business Description',
                      icon: Icons.description,
                      maxLines: 3,
                      enabled: _isEditing,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Account Actions Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.security, color: AppTheme.primary),
                    title: Text('Verification Documents', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      (docUrl != null && docUrl.isNotEmpty)
                          ? 'Uploaded & Under Verification'
                          : 'Pending Document Upload',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Document management modal')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.help_outline, color: AppTheme.primary),
                    title: Text('Vendor Support & Help', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    subtitle: Text('Contact Admin or view FAQs', style: GoogleFonts.inter(fontSize: 12)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      'Logout Account',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.red),
                    ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600),
          prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
          filled: !enabled,
          fillColor: enabled ? Colors.white : Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppTheme.primary, width: 2),
          ),
        ),
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green.shade700;
      case 'rejected':
        return Colors.red.shade700;
      case 'suspended':
        return Colors.orange.shade800;
      default:
        return Colors.amber.shade800;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'suspended':
        return Icons.block;
      default:
        return Icons.hourglass_top;
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<VendorDashboardProvider>(context, listen: false);
      final updateData = {
        'business_name': _businessNameController.text.trim(),
        'owner_name': _ownerNameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
        'address': _addressController.text.trim(),
        'experience_years': int.tryParse(_experienceController.text.trim()) ?? 1,
        'starting_price': double.tryParse(_startingPriceController.text.trim()) ?? 0,
        'description': _descriptionController.text.trim(),
      };

      final success = await provider.updateProfile(updateData);
      setState(() {
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Profile updated successfully!' : 'Failed to update profile'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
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
