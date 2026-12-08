import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'scan_list_carousel_tile.dart';

/// Animated, swipeable carousel of all scanned cards in the Scan List; cards
/// pass automatically and can be swiped or tapped to enlarge in [CardPreviewScreen].
class ScanListShowcaseCarousel extends StatefulWidget {
  const ScanListShowcaseCarousel({
    super.key,
    required this.entries,
    required this.formatUsd,
    required this.onTapEntry,
    this.onScanTap,
    this.height = 188,
  });

  final List<DeckCardEntry> entries;
  final String Function(double) formatUsd;
  final void Function(int index, DeckCardEntry entry) onTapEntry;
  final VoidCallback? onScanTap;
  final double height;

  @override
  State<ScanListShowcaseCarousel> createState() =>
      _ScanListShowcaseCarouselState();
}

class _ScanListShowcaseCarouselState extends State<ScanListShowcaseCarousel> {
  late final PageController _pageController;
  Timer? _autoPassTimer;
  int _currentIndex = 0;
  DateTime _pauseUntil = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.54);
    _restartAutoPass();
  }

  @override
  void didUpdateWidget(covariant ScanListShowcaseCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.entries.length && widget.entries.isNotEmpty) {
      _currentIndex = widget.entries.length - 1;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentIndex);
      }
    }
    if (oldWidget.entries.length != widget.entries.length) {
      _restartAutoPass();
    }
  }

  void _restartAutoPass() {
    _autoPassTimer?.cancel();
    if (widget.entries.length <= 1) return;
    _autoPassTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted ||
          !_pageController.hasClients ||
          widget.entries.length <= 1 ||
          DateTime.now().isBefore(_pauseUntil)) {
        return;
      }
      final next = (_currentIndex + 1) % widget.entries.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPassTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = widget.entries.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 14,
                color: AuraColors.manaCyan,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.scanCarouselHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AuraColors.silverMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (total > 1) ...[
                const SizedBox(width: 8),
                Text(
                  '${_currentIndex + 1} / $total',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AuraColors.champagneGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
              if (widget.onScanTap != null) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: widget.onScanTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AuraColors.manaCyan,
                    backgroundColor: AuraColors.manaCyan.withValues(alpha: 0.12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                      side: BorderSide(
                        color: AuraColors.manaCyan.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner, size: 14),
                  label: Text(
                    l10n.scanToBinderButton,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(
          height: widget.height,
          child: NotificationListener<UserScrollNotification>(
            onNotification: (_) {
              _pauseUntil = DateTime.now().add(const Duration(seconds: 6));
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: total,
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              itemBuilder: (context, index) {
                final entry = widget.entries[index];
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    var delta = 0.0;
                    if (_pageController.position.haveDimensions &&
                        _pageController.page != null) {
                      delta = (_pageController.page! - index).abs().clamp(0, 1);
                    } else {
                      delta = (index == _currentIndex) ? 0.0 : 1.0;
                    }
                    final scale = 1.0 - (delta * 0.14);
                    final opacity = 1.0 - (delta * 0.35);
                    return Center(
                      child: Transform.scale(
                        scale: scale,
                        child: Opacity(opacity: opacity, child: child),
                      ),
                    );
                  },
                  child: ScanListCarouselTile(
                    entry: entry,
                    priceLabel: widget.formatUsd(entry.estimatedUnitUsd),
                    foilLabel: l10n.foilBadge,
                    onTap: () {
                      _pauseUntil =
                          DateTime.now().add(const Duration(seconds: 6));
                      widget.onTapEntry(index, entry);
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
