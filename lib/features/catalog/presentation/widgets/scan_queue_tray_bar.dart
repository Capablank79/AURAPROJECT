import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/presentation/widgets/holo_foil_card_widget.dart';
import '../../providers/scan_queue_provider.dart';

class ScanQueueTrayBar extends ConsumerWidget {
  const ScanQueueTrayBar({super.key, this.onSaveBatch});

  final VoidCallback? onSaveBatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(scanQueueProvider);
    if (queue.items.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.solarGold.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                l10n.scanQueueReadyLabel(queue.totalCount),
                style: const TextStyle(
                  color: AuraColors.solarGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatUsd(queue.totalEstimatedUsd),
                style: const TextStyle(
                  color: AuraColors.emeraldAura,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (onSaveBatch != null)
                FilledButton.tonal(
                  onPressed: onSaveBatch,
                  child: Text(l10n.saveItemButton),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: queue.items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final entry = queue.items[index];
                return InkWell(
                  onTap: () =>
                      ref.read(scanQueueProvider.notifier).toggleFoil(index),
                  onLongPress: () => ref
                      .read(scanQueueProvider.notifier)
                      .updateQuantity(index, -1),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: HoloFoilImageEffect(
                          enabled: entry.isFoil,
                          tiltX: 0.14,
                          tiltY: -0.12,
                          child: Image.network(
                            entry.card.imageUrl,
                            width: 36,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 36,
                              height: 52,
                              child: Icon(Icons.style_outlined, size: 18),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: entry.isFoil
                                ? AuraColors.psychicMagenta
                                : AuraColors.obsidianVoid,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${entry.quantity}x',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
