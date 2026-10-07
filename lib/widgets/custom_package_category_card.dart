// lib/widgets/custom_package_category_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class CustomPackageCategoryCard extends StatelessWidget {
  final String categoryName;
  final IconData icon;
  final int selectedCount;
  final bool isCompleted;
  final bool isCurrent;
  final VoidCallback onTap;

  const CustomPackageCategoryCard({
    super.key,
    required this.categoryName,
    required this.icon,
    required this.selectedCount,
    required this.onTap,
    this.isCompleted = false,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppTheme.primary.withValues(alpha: 0.05)
              : isCompleted
                  ? AppTheme.success.withValues(alpha: 0.04)
                  : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent
                ? AppTheme.primary
                : isCompleted
                    ? AppTheme.success.withValues(alpha: 0.5)
                    : AppTheme.primary.withValues(alpha: 0.12),
            width: isCurrent ? 2 : 1,
          ),
          boxShadow: isCurrent || isCompleted ? AppTheme.luxuryShadow : null,
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: isCompleted
                    ? const LinearGradient(
                        colors: [Color(0xFF2C6B38), Color(0xFF3A8B4A)],
                      )
                    : isCurrent
                        ? AppTheme.primaryGradient
                        : null,
                color: isCompleted || isCurrent ? null : AppTheme.roseLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle_rounded : icon,
                color: isCompleted || isCurrent ? Colors.white : AppTheme.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoryName,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    selectedCount > 0
                        ? '$selectedCount service${selectedCount > 1 ? 's' : ''} selected'
                        : 'Tap to browse & select',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: selectedCount > 0 ? AppTheme.success : AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Badge
            if (selectedCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '✓ $selectedCount',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.success,
                  ),
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.primary.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }
}
