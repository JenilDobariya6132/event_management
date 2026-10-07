// lib/screens/custom_package_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/package_step_indicator.dart';
import '../widgets/custom_package_category_card.dart';
import '../widgets/budget_progress_widget.dart';
import '../widgets/package_price_summary.dart';
import 'select_package_service_screen.dart';
import 'package_summary_screen.dart';
import 'package_quote_screen.dart';

class CustomPackageScreen extends StatefulWidget {
  const CustomPackageScreen({super.key});

  @override
  State<CustomPackageScreen> createState() => _CustomPackageScreenState();
}

class _CustomPackageScreenState extends State<CustomPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();

  // Step 1 form controllers
  final _brideNameCtrl    = TextEditingController();
  final _groomNameCtrl    = TextEditingController();
  final _locationCtrl     = TextEditingController();
  final _guestCountCtrl   = TextEditingController(text: '100');
  final _budgetCtrl       = TextEditingController();
  final _packageNameCtrl  = TextEditingController();
  DateTime? _weddingDate;
  String _weddingType  = 'Full Wedding';
  String _weddingStyle = 'Royal Traditional';

  static const _stepLabels = [
    'Details', 'Venue', 'Catering', 'Photography',
    'Decoration', 'Makeup', 'DJ/Music', 'More',
    'Review', 'Quote'
  ];

  static const _categories = [
    {'name': 'Venue',           'icon': Icons.location_city_rounded},
    {'name': 'Catering',        'icon': Icons.restaurant_rounded},
    {'name': 'Photography',     'icon': Icons.camera_alt_rounded},
    {'name': 'Decoration',      'icon': Icons.local_florist_rounded},
    {'name': 'Makeup',          'icon': Icons.face_rounded},
    {'name': 'DJ / Music',      'icon': Icons.music_note_rounded},
    {'name': 'Videography',     'icon': Icons.videocam_rounded},
    {'name': 'Mehndi',          'icon': Icons.brush_rounded},
    {'name': 'Wedding Cake',    'icon': Icons.cake_rounded},
    {'name': 'Transportation',  'icon': Icons.directions_car_rounded},
    {'name': 'Accommodation',   'icon': Icons.hotel_rounded},
    {'name': 'Invitation Cards','icon': Icons.mail_rounded},
    {'name': 'Bridal Wear',     'icon': Icons.checkroom_rounded},
    {'name': 'Groom Wear',      'icon': Icons.accessibility_new_rounded},
    {'name': 'Jewellery',       'icon': Icons.diamond_rounded},
    {'name': 'Choreographer',   'icon': Icons.directions_run_rounded},
    {'name': 'Florist',         'icon': Icons.eco_rounded},
    {'name': 'Lighting',        'icon': Icons.light_mode_rounded},
    {'name': 'Priest / Pandit', 'icon': Icons.self_improvement_rounded},
  ];

  // Step 1 = Details (index 0)
  // Step 2-7 = Categories 0-5 (Venue…DJ)
  // Step 8 = Other Services (categories 6-18)
  // Step 9 = Review
  // Step 10 = Quote

  @override
  void dispose() {
    _pageController.dispose();
    _brideNameCtrl.dispose();
    _groomNameCtrl.dispose();
    _locationCtrl.dispose();
    _guestCountCtrl.dispose();
    _budgetCtrl.dispose();
    _packageNameCtrl.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    Provider.of<CustomPackageProvider>(context, listen: false).setStep(page);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 90)),
      firstDate: now,
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _weddingDate = picked);
    }
  }

  Future<void> _submitStep1() async {
    if (!_formKey.currentState!.validate()) return;
    if (_weddingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a wedding date'), backgroundColor: AppTheme.error),
      );
      return;
    }

    final provider = Provider.of<CustomPackageProvider>(context, listen: false);

    final packageName = _packageNameCtrl.text.trim().isNotEmpty
        ? _packageNameCtrl.text.trim()
        : "${_groomNameCtrl.text.trim()}'s ${_locationCtrl.text.trim()} Wedding Package";

    final res = await provider.createPackage({
      'package_name':    packageName,
      'bride_name':      _brideNameCtrl.text.trim(),
      'groom_name':      _groomNameCtrl.text.trim(),
      'wedding_date':    '${_weddingDate!.year}-${_weddingDate!.month.toString().padLeft(2, '0')}-${_weddingDate!.day.toString().padLeft(2, '0')}',
      'wedding_location': _locationCtrl.text.trim(),
      'guest_count':     int.tryParse(_guestCountCtrl.text) ?? 100,
      'wedding_type':    _weddingType,
      'wedding_style':   _weddingStyle,
      'budget':          double.tryParse(_budgetCtrl.text.replaceAll(',', '')) ?? 500000.0,
    });

    if (res['success'] == true || (res['message'] ?? '').toString().contains('Network')) {
      _goToPage(1);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomPackageProvider>(context);
    final step     = provider.currentStep;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Customize Wedding Package',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (step > 0) {
              _goToPage(step - 1);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          Container(
            color: AppTheme.cardBg,
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: PackageStepIndicator(
              currentStep: step,
              totalSteps: _stepLabels.length,
              stepLabels: _stepLabels,
            ),
          ),
          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1WeddingDetails(),
                ..._buildCategorySteps(),
                _buildOtherServicesStep(),
                _buildReviewStep(provider),
                _buildQuoteStep(provider),
              ],
            ),
          ),
          // Bottom bar
          if (step > 0 && step < _stepLabels.length - 1)
            _buildBottomBar(provider, step),
        ],
      ),
    );
  }

  // ─── Step 1: Wedding Details ────────────────────────────────────
  Widget _buildStep1WeddingDetails() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(title: '💍 Wedding Details', subtitle: 'Tell us about your special day'),
            const SizedBox(height: 20),

            // Package Name
            _buildTextField(
              controller: _packageNameCtrl,
              label: 'Package Name (optional)',
              hint: 'e.g. Aarav & Ananya\'s Udaipur Package',
              icon: Icons.auto_awesome_rounded,
            ),
            const SizedBox(height: 14),

            Row(children: [
              Expanded(child: _buildTextField(
                controller: _brideNameCtrl,
                label: 'Bride Name *',
                icon: Icons.person_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildTextField(
                controller: _groomNameCtrl,
                label: 'Groom Name *',
                icon: Icons.person_rounded,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              )),
            ]),
            const SizedBox(height: 14),

            // Wedding Date
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, color: AppTheme.primary, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _weddingDate != null
                            ? '${_weddingDate!.day}/${_weddingDate!.month}/${_weddingDate!.year}'
                            : 'Select Wedding Date *',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: _weddingDate != null ? AppTheme.textDark : AppTheme.textMuted.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded, color: AppTheme.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            _buildTextField(
              controller: _locationCtrl,
              label: 'Wedding Location *',
              hint: 'e.g. Udaipur, Rajasthan',
              icon: Icons.location_on_rounded,
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),

            Row(children: [
              Expanded(child: _buildTextField(
                controller: _guestCountCtrl,
                label: 'Number of Guests *',
                hint: '100',
                icon: Icons.groups_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) return 'Invalid';
                  return null;
                },
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildTextField(
                controller: _budgetCtrl,
                label: 'Total Budget (₹) *',
                hint: '5,00,000',
                icon: Icons.account_balance_wallet_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = double.tryParse((v ?? '').replaceAll(',', ''));
                  if (n == null || n <= 0) return 'Invalid budget';
                  return null;
                },
              )),
            ]),
            const SizedBox(height: 14),

            // Wedding Type
            _buildDropdown(
              label: 'Wedding Type',
              value: _weddingType,
              icon: Icons.celebration_rounded,
              items: ['Full Wedding', 'Reception', 'Sangeet', 'Haldi', 'Mehendi', 'Engagement', 'Cocktail Party'],
              onChanged: (v) => setState(() => _weddingType = v!),
            ),
            const SizedBox(height: 14),

            // Wedding Style
            _buildDropdown(
              label: 'Wedding Style',
              value: _weddingStyle,
              icon: Icons.palette_rounded,
              items: ['Royal Traditional', 'Contemporary', 'Destination', 'Beach Wedding', 'Garden Wedding', 'Palace Wedding', 'Minimalist'],
              onChanged: (v) => setState(() => _weddingStyle = v!),
            ),
            const SizedBox(height: 32),

            // Continue CTA
            SizedBox(
              width: double.infinity,
              child: Consumer<CustomPackageProvider>(
                builder: (_, p, __) => ElevatedButton.icon(
                  onPressed: p.isSaving ? null : _submitStep1,
                  icon: p.isSaving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.arrow_forward_rounded),
                  label: Text(p.isSaving ? 'Creating...' : 'Continue — Select Services'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ─── Steps 2-7: Category Steps ──────────────────────────────────
  List<Widget> _buildCategorySteps() {
    // Steps 1-6 → categories 0-5 (Venue, Catering, Photography, Decoration, Makeup, DJ)
    return List.generate(6, (i) {
      final cat = _categories[i];
      return _CategorySelectorStep(
        categoryName: cat['name'] as String,
        categoryIcon: cat['icon'] as IconData,
        stepIndex: i + 1,
        onContinue: () => _goToPage(i + 2),
        onBack: () => _goToPage(i),
      );
    });
  }

  // ─── Step 8: Other Services ──────────────────────────────────────
  Widget _buildOtherServicesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: '✨ Additional Services', subtitle: 'Select from 13+ more categories'),
          const SizedBox(height: 16),
          Consumer<CustomPackageProvider>(
            builder: (_, provider, __) => Column(
              children: _categories.skip(6).map((cat) {
                final name  = cat['name'] as String;
                final icon  = cat['icon'] as IconData;
                final count = provider.serviceCountForCategory(name);
                return CustomPackageCategoryCard(
                  categoryName: name,
                  icon: icon,
                  selectedCount: count,
                  isCompleted: count > 0,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SelectPackageServiceScreen(categoryName: name, categoryIcon: icon),
                  )),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => _goToPage(6),
              child: const Text('← Back'),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(
              onPressed: () => _goToPage(8),
              child: const Text('Review Package →'),
            )),
          ]),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ─── Step 9: Review ──────────────────────────────────────────────
  Widget _buildReviewStep(CustomPackageProvider provider) {
    return PackageSummaryScreen(
      isEmbedded: true,
      onContinue: () => _goToPage(9),
    );
  }

  // ─── Step 10: Quote ───────────────────────────────────────────────
  Widget _buildQuoteStep(CustomPackageProvider provider) {
    return PackageQuoteScreen(isEmbedded: true);
  }

  // ─── Bottom Bar ───────────────────────────────────────────────────
  Widget _buildBottomBar(CustomPackageProvider provider, int step) {
    final summary = provider.summary;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${summary.serviceCount} services · ${summary.vendorCount} vendors',
                  style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
                ),
                Text(
                  _fmtPrice(summary.grandTotal),
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: summary.isOverBudget ? AppTheme.error : AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _goToPage(step + 1),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
            child: Text(step == 7 ? 'Review Package' : 'Continue →'),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        labelStyle: GoogleFonts.poppins(fontSize: 13),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        labelStyle: GoogleFonts.poppins(fontSize: 13),
      ),
      items: items.map((v) => DropdownMenuItem(
        value: v,
        child: Text(v, style: GoogleFonts.poppins(fontSize: 13)),
      )).toList(),
      onChanged: onChanged,
    );
  }

  String _fmtPrice(double v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)} Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)} L';
    return '₹${v.toStringAsFixed(0)}';
  }
}

// ─── Embedded Category Step ────────────────────────────────────────
class _CategorySelectorStep extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;
  final int stepIndex;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  const _CategorySelectorStep({
    required this.categoryName,
    required this.categoryIcon,
    required this.stepIndex,
    required this.onContinue,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomPackageProvider>(
      builder: (_, provider, __) {
        final count    = provider.serviceCountForCategory(categoryName);
        final services = provider.servicesForCategory(categoryName);

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title: categoryName,
                subtitle: 'Select your preferred $categoryName vendor',
              ),
              const SizedBox(height: 16),
              // Browse button
              GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SelectPackageServiceScreen(
                    categoryName: categoryName,
                    categoryIcon: categoryIcon,
                  ),
                )),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.goldGlowShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(categoryIcon, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              count > 0 ? '$count vendor selected' : 'Browse $categoryName Vendors',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              count > 0 ? 'Tap to change or add more options' : 'View available vendors, packages & pricing',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Selected services list
              if (services.isNotEmpty) ...[
                Text('Selected:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                const SizedBox(height: 8),
                ...services.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.serviceName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                              Text('${s.vendorName} · ₹${s.totalPrice.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              const Spacer(),
              // Nav buttons
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: onBack,
                  child: const Text('← Back'),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: onContinue,
                  child: Text(count > 0 ? 'Continue →' : 'Skip →'),
                )),
              ]),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
        const SizedBox(height: 4),
        Text(subtitle, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
      ],
    );
  }
}
