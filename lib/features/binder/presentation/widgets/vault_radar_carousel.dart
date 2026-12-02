import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class VaultRadarCarousel extends ConsumerStatefulWidget {
  const VaultRadarCarousel({super.key});

  @override
  ConsumerState<VaultRadarCarousel> createState() => _VaultRadarCarouselState();
}

class _VaultRadarCarouselState extends ConsumerState<VaultRadarCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) {
        return;
      }
      final next = (_index + 1) % 3;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l10n.radarTitle.toUpperCase(),
              style: const TextStyle(
                color: AuraColors.silverMuted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            for (var i = 0; i < 3; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.only(left: 4),
                width: _index == i ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _index == i
                      ? AuraColors.solarGold
                      : AuraColors.silverMuted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 148,
          child: PageView(
            controller: _controller,
            onPageChanged: (value) => setState(() => _index = value),
            children: [
              _FeaturedCardsSlide(l10n: l10n, formatUsd: formatUsd),
              _InfoSlide(
                tag: l10n.radarNewsTag,
                title: l10n.radarNewsTitle,
                body: l10n.radarNewsBody,
                accentColor: AuraColors.solarGold,
              ),
              _InfoSlide(
                tag: l10n.radarEventTag,
                title: l10n.radarEventTitle,
                body: l10n.radarEventBody,
                accentColor: AuraColors.emeraldAura,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeaturedCardsSlide extends StatelessWidget {
  const _FeaturedCardsSlide({required this.l10n, required this.formatUsd});

  final AppLocalizations l10n;
  final String Function(double) formatUsd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF151829), AuraColors.smokedCharcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AuraColors.manaCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _TagChip(
                label: l10n.radarFeaturedTag,
                color: AuraColors.manaCyan,
              ),
              const Spacer(),
              Text(
                l10n.radarTrendLabel,
                style: const TextStyle(
                  color: AuraColors.emeraldAura,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _MiniCardTile(
                    name: 'The One Ring',
                    price: formatUsd(68.40),
                    borderColor: AuraColors.solarGold,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniCardTile(
                    name: 'Umbreon VMAX',
                    price: formatUsd(890.00),
                    borderColor: AuraColors.manaCyan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCardTile extends StatelessWidget {
  const _MiniCardTile({
    required this.name,
    required this.price,
    required this.borderColor,
  });

  final String name;
  final String price;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AuraColors.obsidianVoid,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AuraColors.pureWhite,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            price,
            style: const TextStyle(
              color: AuraColors.emeraldAura,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSlide extends StatelessWidget {
  const _InfoSlide({
    required this.tag,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  final String tag;
  final String title;
  final String body;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A162B), AuraColors.smokedCharcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _TagChip(label: tag, color: accentColor),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AuraColors.pureWhite,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AuraColors.silverMuted,
              fontSize: 11,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
