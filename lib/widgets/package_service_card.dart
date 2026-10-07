// lib/widgets/package_service_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../widgets/rating_stars.dart';

class PackageServiceCard extends StatefulWidget {
  final String vendorName;
  final String categoryName;
  final String? imageUrl;
  final String? description;
  final double rating;
  final int totalReviews;
  final String location;
  final double startingPrice;
  final List<String> features;
  final bool isSelected;
  final bool showPackageOptions;
  final List<String> packageOptions;
  final String? selectedOption;
  final VoidCallback onSelect;
  final VoidCallback? onRemove;
  final ValueChanged<String>? onOptionChanged;

  const PackageServiceCard({
    super.key,
    required this.vendorName,
    required this.categoryName,
    this.imageUrl,
    this.description,
    required this.rating,
    required this.totalReviews,
    required this.location,
    required this.startingPrice,
    required this.features,
    required this.isSelected,
    required this.onSelect,
    this.onRemove,
    this.showPackageOptions = false,
    this.packageOptions = const [],
    this.selectedOption,
    this.onOptionChanged,
  });

  @override
  State<PackageServiceCard> createState() => _PackageServiceCardState();
}

class _PackageServiceCardState extends State<PackageServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '₹${(v / 1000).toStringAsFixed(1)}K';
    return '₹${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTapDown: (_) => _animCtrl.forward(),
        onTapUp: (_) => _animCtrl.reverse(),
        onTapCancel: () => _animCtrl.reverse(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isSelected
                  ? AppTheme.primary
                  : AppTheme.primary.withValues(alpha: 0.1),
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: AppTheme.luxuryShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image + Selected Badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: widget.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: widget.imageUrl!,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _placeholderImage(),
                          )
                        : _placeholderImage(),
                  ),
                  // Dark overlay
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: AppTheme.darkOverlayGradient,
                        ),
                      ),
                    ),
                  ),
                  // Category badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryDark.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.categoryName,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  // Selected tick
                  if (widget.isSelected)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppTheme.success,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  // Price
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'From ${_fmt(widget.startingPrice)}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + rating
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.vendorName,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RatingStars(rating: widget.rating),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Location
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          widget.location,
                          style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${widget.totalReviews} reviews)',
                          style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                    // Description
                    if (widget.description != null && widget.description!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                    // Features
                    if (widget.features.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.features.take(4).map((f) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.roseLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            f,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )).toList(),
                      ),
                    ],
                    // Package options dropdown
                    if (widget.showPackageOptions && widget.packageOptions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: widget.selectedOption ?? widget.packageOptions.first,
                        decoration: InputDecoration(
                          labelText: 'Select Package Option',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: widget.packageOptions.map((opt) => DropdownMenuItem(
                          value: opt,
                          child: Text(opt, style: GoogleFonts.poppins(fontSize: 13)),
                        )).toList(),
                        onChanged: widget.onOptionChanged != null
                            ? (v) => widget.onOptionChanged!(v!)
                            : null,
                      ),
                    ],
                    const SizedBox(height: 14),
                    // Action button
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: widget.onSelect,
                            icon: Icon(
                              widget.isSelected ? Icons.edit_rounded : Icons.add_circle_rounded,
                              size: 18,
                            ),
                            label: Text(widget.isSelected ? 'Selected — Change' : 'Add to Package'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.isSelected ? AppTheme.success : AppTheme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        if (widget.isSelected && widget.onRemove != null) ...[
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: widget.onRemove,
                            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                            tooltip: 'Remove',
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.error.withValues(alpha: 0.1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      height: 160,
      width: double.infinity,
      color: AppTheme.roseLight,
      child: const Icon(Icons.business_rounded, size: 48, color: AppTheme.primary),
    );
  }
}
