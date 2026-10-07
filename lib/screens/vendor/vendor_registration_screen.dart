// lib/screens/vendor/vendor_registration_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vendor_provider.dart';
import 'vendor_login_screen.dart';
import 'vendor_main_screen.dart';

class VendorRegistrationScreen extends StatefulWidget {
  const VendorRegistrationScreen({super.key});

  @override
  State<VendorRegistrationScreen> createState() => _VendorRegistrationScreenState();
}

class _VendorRegistrationScreenState extends State<VendorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageCtrl = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  // Page 1 fields
  final _ownerCtrl   = TextEditingController();
  final _bizCtrl     = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  bool _obscure = true;

  // Page 2 fields
  int? _selectedCategoryId;
  final _cityCtrl     = TextEditingController();
  final _addressCtrl  = TextEditingController();
  final _expCtrl      = TextEditingController(text: '0');
  final _priceCtrl    = TextEditingController();

  // Page 3 fields
  final _descCtrl = TextEditingController();
  final _logoCtrl = TextEditingController();

  void _nextPage() {
    if (_currentPage < 2) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentPage++);
    } else {
      _register();
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final res = await auth.register(
      fullName: _ownerCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      role: 'vendor',
      businessName: _bizCtrl.text.trim(),
      categoryId: _selectedCategoryId ?? 1,
      city: _cityCtrl.text.trim(),
    );

    setState(() => _isLoading = false);
    if (!mounted) return;

    if (res['success'] == true) {
      final user = auth.user;
      if (user?.role == 'vendor') {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const VendorMainScreen()),
          (r) => false,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['message'] ?? 'Registration failed.'),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendorProvider = Provider.of<VendorProvider>(context);
    final categories = vendorProvider.categories;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Vendor Registration', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  _pageCtrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  setState(() => _currentPage--);
                })
            : null,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: List.generate(3, (i) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= _currentPage ? AppTheme.primary : AppTheme.accentLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                )),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(['Personal Info', 'Business Details', 'Description & Logo'][_currentPage],
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.primary)),
                  Text('Step ${_currentPage + 1} of 3',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildPage1(),
                  _buildPage2(categories),
                  _buildPage3(),
                ],
              ),
            ),

            // Next / Submit button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_currentPage < 2 ? 'Continue →' : 'Register Business',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          _field(_ownerCtrl, 'Owner / Manager Name', Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          const SizedBox(height: 14),
          _field(_bizCtrl, 'Business Name', Icons.storefront_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          const SizedBox(height: 14),
          _field(_emailCtrl, 'Business Email', Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => !v!.contains('@') ? 'Valid email required' : null),
          const SizedBox(height: 14),
          _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.length < 10 ? 'Valid phone required' : null),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscure,
            style: GoogleFonts.poppins(color: AppTheme.textDark),
            decoration: InputDecoration(
              labelText: 'Password',
              labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppTheme.textMuted),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPage2(List categories) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          // Category dropdown
          DropdownButtonFormField<int>(
            value: _selectedCategoryId,
            decoration: InputDecoration(
              labelText: 'Business Category',
              labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
              prefixIcon: const Icon(Icons.category_outlined, color: AppTheme.primary),
            ),
            items: categories.isNotEmpty
                ? categories.map((c) => DropdownMenuItem<int>(
                    value: c.id, child: Text(c.name, style: GoogleFonts.poppins(fontSize: 14)))).toList()
                : _defaultCategories(),
            onChanged: (v) => setState(() => _selectedCategoryId = v),
            validator: (v) => v == null ? 'Select a category' : null,
          ),
          const SizedBox(height: 14),
          _field(_cityCtrl, 'City / Town', Icons.location_city_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null),
          const SizedBox(height: 14),
          _field(_addressCtrl, 'Business Address', Icons.place_outlined, maxLines: 2),
          const SizedBox(height: 14),
          _field(_expCtrl, 'Years of Experience', Icons.workspace_premium_outlined,
              keyboardType: TextInputType.number),
          const SizedBox(height: 14),
          _field(_priceCtrl, 'Starting Price (₹)', Icons.currency_rupee,
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null),
        ],
      ),
    );
  }

  Widget _buildPage3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          TextFormField(
            controller: _descCtrl,
            maxLines: 5,
            style: GoogleFonts.poppins(color: AppTheme.textDark),
            decoration: InputDecoration(
              labelText: 'Business Description',
              labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
              alignLabelWithHint: true,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 70),
                child: Icon(Icons.description_outlined, color: AppTheme.primary),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _field(_logoCtrl, 'Business Logo URL (optional)', Icons.image_outlined),
          const SizedBox(height: 16),
          // Preview logo
          if (_logoCtrl.text.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(_logoCtrl.text, height: 100, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox()),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your profile will be reviewed by admin. You can start adding services after approval.',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? keyboardType, String? Function(String?)? validator, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.poppins(color: AppTheme.textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
        prefixIcon: Icon(icon, color: AppTheme.primary),
      ),
      validator: validator,
    );
  }

  List<DropdownMenuItem<int>> _defaultCategories() => [
    _catItem(1, 'Venue'), _catItem(2, 'Catering'), _catItem(3, 'Decoration'),
    _catItem(4, 'Makeup'), _catItem(5, 'Photography'), _catItem(6, 'Videography'),
    _catItem(7, 'DJ & Music'), _catItem(8, 'Destination Wedding'), _catItem(9, 'Wedding Planner'),
    _catItem(10, 'Mehndi'), _catItem(11, 'Invitation Cards'), _catItem(12, 'Wedding Cake'),
    _catItem(13, 'Bridal Wear'), _catItem(14, 'Groom Wear'), _catItem(15, 'Jewellery'),
    _catItem(16, 'Transportation'), _catItem(17, 'Hotel & Stay'), _catItem(18, 'Priest / Pandit'),
    _catItem(19, 'Choreographer'), _catItem(20, 'Lighting'), _catItem(21, 'Florist'),
    _catItem(22, 'Other Services'),
  ];

  DropdownMenuItem<int> _catItem(int id, String name) =>
      DropdownMenuItem<int>(value: id, child: Text(name, style: GoogleFonts.poppins(fontSize: 14)));
}
