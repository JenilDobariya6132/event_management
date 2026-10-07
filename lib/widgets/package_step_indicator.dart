// lib/widgets/package_step_indicator.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class PackageStepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> stepLabels;

  const PackageStepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepLabels,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Progress Bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          height: 6,
          decoration: BoxDecoration(
            color: AppTheme.accentLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: LayoutBuilder(
            builder: (_, constraints) {
              final progress = totalSteps > 1
                  ? currentStep / (totalSteps - 1)
                  : 1.0;
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  width: constraints.maxWidth * progress.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // Step dots
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: totalSteps,
            itemBuilder: (_, i) {
              final isDone    = i < currentStep;
              final isCurrent = i == currentStep;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isCurrent ? 32 : 28,
                      height: isCurrent ? 32 : 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? AppTheme.success
                            : isCurrent
                                ? AppTheme.primary
                                : AppTheme.accentLight,
                        boxShadow: isCurrent ? AppTheme.goldGlowShadow : null,
                        border: isCurrent
                            ? Border.all(color: AppTheme.primary, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                            : Text(
                                '${i + 1}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent ? Colors.white : AppTheme.textMuted,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (i < stepLabels.length)
                      SizedBox(
                        width: 56,
                        child: Text(
                          stepLabels[i],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 8.5,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w400,
                            color: isCurrent ? AppTheme.primary : AppTheme.textMuted,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
