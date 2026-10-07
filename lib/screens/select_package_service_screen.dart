// lib/screens/select_package_service_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../providers/vendor_provider.dart';
import '../widgets/package_service_card.dart';
import '../models/vendor_model.dart';

class SelectPackageServiceScreen extends StatefulWidget {
  final String categoryName;
  final IconData categoryIcon;

  const SelectPackageServiceScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
  });

  @override
  State<SelectPackageServiceScreen> createState() => _SelectPackageServiceScreenState();
}

class _SelectPackageServiceScreenState extends State<SelectPackageServiceScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCity = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vp = Provider.of<VendorProvider>(context, listen: false);
      vp.fetchVendors(categoryId: _getCategoryId(vp));
    });
  }

  int _getCategoryId(VendorProvider vp) {
    final cat = vp.categories
        .where((c) => c.name.toLowerCase().contains(widget.categoryName.toLowerCase().split(' ').first))
        .firstOrNull;
    return cat?.id ?? 0;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pkgProvider = Provider.of<CustomPackageProvider>(context);
    final vpProvider  = Provider.of<VendorProvider>(context);

    final selectedServices = pkgProvider.servicesForCategory(widget.categoryName);
    final selectedVendorIds = selectedServices.map((s) => s.vendorId).toSet();

    // Filter vendors
    List<VendorModel> vendors = vpProvider.vendors.where((v) {
      if (_selectedCity != 'All' && !v.city.toLowerCase().contains(_selectedCity.toLowerCase())) return false;
      if (_searchCtrl.text.isNotEmpty && !v.businessName.toLowerCase().contains(_searchCtrl.text.toLowerCase())) return false;
      return true;
    }).toList();

    // Add demo vendors if empty
    if (vendors.isEmpty) {
      vendors = _getDemoVendors(widget.categoryName);
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.categoryIcon, size: 20, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(widget.categoryName, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search + filter bar
          Container(
            color: AppTheme.cardBg,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.categoryName} vendors...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                // City chips
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _cities.length,
                    itemBuilder: (_, i) {
                      final city     = _cities[i];
                      final selected = _selectedCity == city;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(city, style: GoogleFonts.poppins(fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.w500, color: selected ? Colors.white : AppTheme.primary)),
                          selected: selected,
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.roseLight,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          side: BorderSide(color: selected ? AppTheme.primary : AppTheme.accent.withValues(alpha: 0.3)),
                          onSelected: (v) { if (v) setState(() => _selectedCity = city); },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Category-specific sub-options hint
          if (_getCategorySubOptions(widget.categoryName).isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_rounded, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Available options: ${_getCategorySubOptions(widget.categoryName).join(' · ')}',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ),
            ),

          // Selected count banner
          if (selectedServices.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    '${selectedServices.length} vendor(s) selected from ${widget.categoryName}',
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.success),
                  ),
                ],
              ),
            ),

          // Vendor list
          Expanded(
            child: vpProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : vendors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(widget.categoryIcon, size: 48, color: AppTheme.primary.withValues(alpha: 0.3)),
                            const SizedBox(height: 16),
                            Text('No vendors found', style: GoogleFonts.poppins(color: AppTheme.textMuted)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                        itemCount: vendors.length,
                        itemBuilder: (_, i) {
                          final vendor   = vendors[i];
                          final isSelected = selectedVendorIds.contains(vendor.id);
                          final subOptions = _getCategorySubOptions(widget.categoryName);

                          return PackageServiceCard(
                            vendorName: vendor.businessName,
                            categoryName: widget.categoryName,
                            imageUrl: vendor.profileImage ?? _getDefaultImage(widget.categoryName),
                            description: vendor.description,
                            rating: vendor.rating,
                            totalReviews: vendor.totalReviews,
                            location: vendor.city,
                            startingPrice: vendor.startingPrice,
                            features: subOptions,
                            isSelected: isSelected,
                            showPackageOptions: subOptions.length > 1,
                            packageOptions: subOptions,
                            onSelect: () => _selectVendor(context, vendor, pkgProvider),
                            onRemove: isSelected
                                ? () => _removeVendor(context, vendor, pkgProvider)
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectVendor(BuildContext ctx, VendorModel vendor, CustomPackageProvider provider) async {
    if (provider.activePackage == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('Please complete Step 1 (Wedding Details) first.'), backgroundColor: AppTheme.warning),
      );
      return;
    }

    final categoryName = widget.categoryName;
    final isCatering   = categoryName.toLowerCase().contains('cater');

    // For catering: get price per plate
    double? pricePerPlate;
    double unitPrice = vendor.startingPrice;

    if (isCatering) {
      pricePerPlate = vendor.startingPrice / (provider.activePackage!.guestCount > 0 ? provider.activePackage!.guestCount : 1);
      if (pricePerPlate < 100) pricePerPlate = 500.0; // minimum plate price
    }

    final res = await provider.addService({
      'package_id':    provider.activePackage!.id,
      'category_name': categoryName,
      'vendor_id':     vendor.id,
      'vendor_name':   vendor.businessName,
      'service_name':  '${vendor.businessName} — $categoryName Package',
      'unit_price':    unitPrice,
      if (pricePerPlate != null) 'price_per_plate': pricePerPlate,
    });

    if (ctx.mounted) {
      if (res['success'] == true || (res['message'] ?? '').toString().contains('Network')) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text('${vendor.businessName} added to your package! ✓'),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error adding service'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _removeVendor(BuildContext ctx, VendorModel vendor, CustomPackageProvider provider) async {
    final services = provider.servicesForCategory(widget.categoryName)
        .where((s) => s.vendorId == vendor.id)
        .toList();
    if (services.isEmpty) return;

    final res = await provider.removeService(services.first.id);
    if (ctx.mounted) {
      if (res['success'] == true || (res['message'] ?? '').toString().contains('Network')) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('${vendor.businessName} removed from package.'), backgroundColor: AppTheme.warning),
        );
      }
    }
  }

  // ─── Static Data ────────────────────────────────────────────────
  static const _cities = ['All', 'Udaipur', 'Mumbai', 'Delhi', 'Jaipur', 'Goa', 'Ahmedabad', 'Surat', 'Bengaluru'];

  List<String> _getCategorySubOptions(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('photo')) return ['Traditional', 'Candid', 'Drone', 'Pre-Wedding', 'Wedding Film', 'Album'];
    if (c.contains('decor')) return ['Stage Decor', 'Mandap', 'Flower Decor', 'Entrance', 'Reception', 'Lighting'];
    if (c.contains('makeup')) return ['Bridal Makeup', 'Groom Makeup', 'Engagement', 'Reception', 'Hair Styling'];
    if (c.contains('dj') || c.contains('music')) return ['DJ', 'Sound System', 'Lighting', 'Live Band', '4 Hours', '8 Hours'];
    if (c.contains('cater')) return ['Veg', 'Non-Veg', 'Jain', 'North Indian', 'South Indian', 'Multi-Cuisine'];
    if (c.contains('venue')) return ['Indoor', 'Outdoor', 'Lawn', 'Rooftop', 'Palace', 'Beach', 'Garden'];
    if (c.contains('video')) return ['Cinematography', 'Drone', 'Same-Day Edit', 'Documentary'];
    if (c.contains('hotel') || c.contains('accomm')) return ['Deluxe', 'Suite', 'Single', 'Double', '1 Night', '3 Nights'];
    if (c.contains('transport')) return ['Car', 'Vintage Car', 'Luxury Bus', 'Helicopter', 'Boat'];
    return [];
  }

  String _getDefaultImage(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('photo')) return 'https://images.unsplash.com/photo-1537633552985-df8429e8048b?w=600';
    if (c.contains('decor')) return 'https://images.unsplash.com/photo-1519225421980-715cb0215aed?w=600';
    if (c.contains('cater')) return 'https://images.unsplash.com/photo-1555244162-803834f70033?w=600';
    if (c.contains('makeup')) return 'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=600';
    if (c.contains('dj')) return 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=600';
    return 'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=600';
  }

  List<VendorModel> _getDemoVendors(String categoryName) {
    final cat = categoryName.toLowerCase();
    final demoData = <Map<String, dynamic>>[
      {
        'id': 9001, 'user_id': 10, 'business_name': 'The Grand Palace $categoryName', 'category_id': 1,
        'city': 'Udaipur', 'starting_price': 350000, 'rating': 4.9, 'total_reviews': 124, 'status': 'approved',
        'profile_image': _getDefaultImage(cat), 'description': 'Premium $categoryName services for royal weddings.',
      },
      {
        'id': 9002, 'user_id': 11, 'business_name': 'Royal $categoryName Studio', 'category_id': 1,
        'city': 'Jaipur', 'starting_price': 180000, 'rating': 4.7, 'total_reviews': 87, 'status': 'approved',
        'profile_image': _getDefaultImage(cat), 'description': 'Award-winning $categoryName specialists.',
      },
      {
        'id': 9003, 'user_id': 12, 'business_name': 'Luxury $categoryName Events', 'category_id': 1,
        'city': 'Mumbai', 'starting_price': 250000, 'rating': 4.8, 'total_reviews': 210, 'status': 'approved',
        'profile_image': _getDefaultImage(cat), 'description': 'Making your wedding dreams come true.',
      },
    ];
    return demoData.map((d) => VendorModel.fromJson(d)).toList();
  }
}
