// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/vendor_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/category_card.dart';
import '../widgets/vendor_card.dart';
import '../widgets/destination_card.dart';
import '../widgets/state_card.dart';
import '../models/state_model.dart';
import 'notifications_screen.dart';
import 'vendor_listing_screen.dart';
import 'vendor_details_screen.dart';
import 'destination_wedding_screen.dart';
import 'destination_details_screen.dart';
import 'explore_screen.dart';
import 'custom_package_screen.dart';
import 'my_custom_packages_screen.dart';
import '../providers/custom_package_provider.dart';
import 'vendor_dashboard_screen.dart';
import 'vendor/vendor_main_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _categoriesScrollController = ScrollController();

  String _selectedDestinationState = 'All';

  final List<String> _destinationStates = [
    'All',
    'Gujarat',
    'Rajasthan',
    'Goa',
    'Kerala',
    'Uttarakhand',
    'Himachal',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
      vendorProvider.fetchCategories();
      vendorProvider.fetchBannersAndOffers();
      vendorProvider.fetchVendors();
      vendorProvider.fetchDestinations();
      vendorProvider.fetchFavorites();
    });
  }

  @override
  void dispose() {
    _categoriesScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final vendorProvider = Provider.of<VendorProvider>(context);
    final user = authProvider.user;

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 768;
    final int gridColumnCount = isDesktop ? 3 : 1;

    final filteredDestinations = vendorProvider.destinations.where((d) {
      if (_selectedDestinationState == 'All') return true;
      final stateQuery = _selectedDestinationState.toLowerCase();
      return d.location.toLowerCase().contains(stateQuery) ||
             d.title.toLowerCase().contains(stateQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () async {
            await vendorProvider.fetchCategories();
            await vendorProvider.fetchVendors();
            await vendorProvider.fetchDestinations();
          },
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imperial Hero Header Card
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      // User Greeting & Notification
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.goldGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppTheme.roseLight,
                                    backgroundImage: CachedNetworkImageProvider(
                                      user?.profileImage ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Namaste, ${user?.fullName ?? 'Royal Guest'} ✨",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.playfairDisplay(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Planning Your Dream Royal Wedding",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: AppTheme.accentLight.withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3), width: 1),
                                ),
                                child: IconButton(
                                  tooltip: 'Vendor Studio Portal',
                                  icon: const Icon(Icons.storefront_rounded, size: 22, color: Color(0xFFE5C158)),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const VendorDashboardScreen()),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3), width: 1),
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.notifications_none_rounded, size: 24, color: AppTheme.accentLight),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Luxury Search Input Bar
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ExploreScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search_rounded, color: AppTheme.primary, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Search venues, caterers, makeup artists...",
                                  style: GoogleFonts.poppins(
                                    color: AppTheme.textMuted.withValues(alpha: 0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.roseLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.tune_rounded, size: 18, color: AppTheme.primary),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Quick Feature Shortcuts Row
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Provider.of<CustomPackageProvider>(context, listen: false).startNewPackage();
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const CustomPackageScreen()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.goldGradient,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: AppTheme.goldGlowShadow,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryDark, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Build Package",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const MyCustomPackagesScreen()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.accentLight.withValues(alpha: 0.4)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      "My Packages",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Customize Wedding Package Hero Feature Banner ─────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF222920), Color(0xFF333C30), Color(0xFF4B5747)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.accentLight.withValues(alpha: 0.3), width: 1.5),
                      boxShadow: AppTheme.luxuryShadow,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                shape: BoxShape.circle,
                                boxShadow: AppTheme.goldGlowShadow,
                              ),
                              child: const Icon(Icons.style_rounded, color: AppTheme.primaryDark, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '✨ Customize Your Package',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.playfairDisplay(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Select Venue, Catering, Photography, Makeup & 16+ categories with live budget tracking!',
                                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.white.withValues(alpha: 0.8), height: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.roseLight,
                                  foregroundColor: AppTheme.primaryDark,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  elevation: 2,
                                ),
                                icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: AppTheme.primaryDark),
                                label: Text(
                                  "Build Package Now",
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  Provider.of<CustomPackageProvider>(context, listen: false).startNewPackage();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const CustomPackageScreen()),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppTheme.accentLight.withValues(alpha: 0.6)),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.folder_special_outlined, size: 18, color: AppTheme.accentLight),
                              label: Text(
                                "My Packages",
                                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const MyCustomPackagesScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Categories Grid Header & Horizontal Cards
                SectionHeader(
                  title: "Wedding Categories",
                  subtitle: "Browse 20+ specialized wedding vendors",
                  actionLabel: "View All",
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ExploreScreen()),
                    );
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 124,
                  child: RawScrollbar(
                    controller: _categoriesScrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    thumbColor: AppTheme.primary,
                    trackColor: AppTheme.accent.withValues(alpha: 0.2),
                    radius: const Radius.circular(10),
                    thickness: 5,
                    padding: const EdgeInsets.only(bottom: 2, left: 16, right: 16),
                    child: ListView.builder(
                      controller: _categoriesScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      itemCount: vendorProvider.categories.length,
                      itemBuilder: (context, index) {
                        final category = vendorProvider.categories[index];
                        return CategoryCard(
                          category: category,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => VendorListingScreen(
                                  categoryId: category.id,
                                  categoryName: category.name,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Featured / Popular Vendors
                SectionHeader(
                  title: "Popular Vendors",
                  subtitle: "Highest rated wedding services & artists",
                  actionLabel: "See All",
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const VendorListingScreen(categoryName: "Popular Vendors")),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: vendorProvider.vendors.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: gridColumnCount,
                            mainAxisExtent: 186,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: isDesktop
                              ? (vendorProvider.vendors.length > 6 ? 6 : vendorProvider.vendors.length)
                              : (vendorProvider.vendors.length > 4 ? 4 : vendorProvider.vendors.length),
                          itemBuilder: (context, index) {
                            final vendor = vendorProvider.vendors[index];
                            return VendorCard(
                              vendor: vendor,
                              width: double.infinity,
                              isFavorite: vendorProvider.isFavorite(vendor.id),
                              onFavoriteToggle: () => vendorProvider.toggleFavorite(vendor.id),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => VendorDetailsScreen(vendorId: vendor.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),

                const SizedBox(height: 24),

                // Destination Weddings Section
                SectionHeader(
                  title: "Destination Weddings",
                  subtitle: "Royal palaces, beach resorts & luxury stays",
                  actionLabel: "Explore All",
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const DestinationWeddingScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // State Filter Chips for Home Screen Destinations
                SizedBox(
                  height: 42,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _destinationStates.length,
                    itemBuilder: (context, index) {
                      final stateName = _destinationStates[index];
                      final isSelected = _selectedDestinationState == stateName;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            stateName,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? Colors.white : AppTheme.primary,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.roseLight,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primary : AppTheme.accent.withValues(alpha: 0.3),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedDestinationState = stateName);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: vendorProvider.destinations.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                      : _selectedDestinationState == 'All'
                          ? GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: gridColumnCount,
                                mainAxisExtent: 196,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                              itemCount: StateModel.defaultStates.length,
                              itemBuilder: (context, index) {
                                final stateItem = StateModel.defaultStates[index];
                                return StateCard(
                                  stateItem: stateItem,
                                  width: double.infinity,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => DestinationWeddingScreen(
                                          initialState: stateItem.stateName,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          : filteredDestinations.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "No destinations found in $_selectedDestinationState.",
                                    style: GoogleFonts.poppins(color: AppTheme.textMuted),
                                  ),
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: gridColumnCount,
                                    mainAxisExtent: 196,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                                  itemCount: filteredDestinations.length,
                                  itemBuilder: (context, index) {
                                    final dest = filteredDestinations[index];
                                    return DestinationCard(
                                      destination: dest,
                                      width: double.infinity,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => DestinationDetailsScreen(destination: dest)),
                                        );
                                      },
                                    );
                                  },
                                ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

