import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';

class SampleCardCanvas extends StatelessWidget {
  const SampleCardCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1F2437),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuraColors.champagneGold, width: 3),
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2B2145), Color(0xFF111522)],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AuraColors.champagneGold.withValues(alpha: 0.75),
            width: 2,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, color: AuraColors.solarGold, size: 48),
              SizedBox(height: 10),
              Text(
                'AURADECK SAMPLE',
                style: TextStyle(
                  color: AuraColors.champagneGold,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
