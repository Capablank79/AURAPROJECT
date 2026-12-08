import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ScanListHeroEmptyCard extends StatefulWidget {
  const ScanListHeroEmptyCard({super.key, required this.onStartScan});

  final VoidCallback onStartScan;

  @override
  State<ScanListHeroEmptyCard> createState() => _ScanListHeroEmptyCardState();
}

class _ScanListHeroEmptyCardState extends State<ScanListHeroEmptyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = 0.28 + (_pulse.value * 0.42);
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF141829), AuraColors.smokedCharcoal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Color.lerp(
                AuraColors.manaCyan,
                AuraColors.solarGold,
                _pulse.value,
              )!.withValues(alpha: glow),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AuraColors.manaCyan.withValues(alpha: glow * 0.25),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AuraColors.obsidianVoid,
              border: Border.all(
                color: AuraColors.solarGold.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.qr_code_scanner,
              size: 38,
              color: AuraColors.solarGold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.scanHeroTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AuraColors.pureWhite,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.scanHeroSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AuraColors.silverMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: widget.onStartScan,
            style: FilledButton.styleFrom(
              backgroundColor: AuraColors.solarGold,
              foregroundColor: AuraColors.obsidianVoid,
              minimumSize: const Size.fromHeight(50),
            ),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(l10n.scanMoreCardsButton),
          ),
        ],
      ),
    );
  }
}
