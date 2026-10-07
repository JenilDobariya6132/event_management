// lib/widgets/selected_service_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../models/custom_package_service_model.dart';

class SelectedServiceCard extends StatelessWidget {
  final CustomPackageServiceModel service;
  final VoidCallback? onRemove;
  final ValueChanged<int>? onQuantityChanged;

  const SelectedServiceCard({
    super.key,
    required this.service,
    this.onRemove,
    this.onQuantityChanged,
  });

  String _fmt(double v) {
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)}L';
    if (v >= 1000) return '₹${(v / 1000).toStringAsFixed(1)}K';
    return '₹${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _categoryIcon(service.categoryName),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.serviceName,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${service.categoryName} · ${service.vendorName}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (service.packageOptionName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      service.packageOptionName!,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppTheme.primary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Quantity control
                      if (onQuantityChanged != null) ...[
                        _QuantityBtn(
                          icon: Icons.remove,
                          onTap: service.quantity > 1
                              ? () => onQuantityChanged!(service.quantity - 1)
                              : null,
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.roseLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${service.quantity}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                        _QuantityBtn(
                          icon: Icons.add,
                          onTap: () => onQuantityChanged!(service.quantity + 1),
                        ),
                        const SizedBox(width: 8),
                      ],
                      // Total price
                      Text(
                        _fmt(service.totalPrice),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      if (service.pricePerPlate != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          '(₹${service.pricePerPlate!.toStringAsFixed(0)}/plate)',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Remove button
            if (onRemove != null)
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, color: AppTheme.error, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.error.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(32, 32),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('venue')) return Icons.location_city_rounded;
    if (c.contains('cater')) return Icons.restaurant_rounded;
    if (c.contains('photo')) return Icons.camera_alt_rounded;
    if (c.contains('decor')) return Icons.local_florist_rounded;
    if (c.contains('makeup')) return Icons.face_rounded;
    if (c.contains('dj') || c.contains('music')) return Icons.music_note_rounded;
    if (c.contains('hotel') || c.contains('accomm')) return Icons.hotel_rounded;
    if (c.contains('transport')) return Icons.directions_car_rounded;
    if (c.contains('mehndi')) return Icons.brush_rounded;
    if (c.contains('cake')) return Icons.cake_rounded;
    if (c.contains('jewel')) return Icons.diamond_rounded;
    if (c.contains('invitation')) return Icons.mail_rounded;
    if (c.contains('priest') || c.contains('pandit')) return Icons.self_improvement_rounded;
    if (c.contains('choreo')) return Icons.directions_run_rounded;
    if (c.contains('florist')) return Icons.eco_rounded;
    if (c.contains('light')) return Icons.light_mode_rounded;
    if (c.contains('video')) return Icons.videocam_rounded;
    return Icons.celebration_rounded;
  }
}

class _QuantityBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QuantityBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: onTap != null ? AppTheme.primary : AppTheme.accentLight,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }
}
