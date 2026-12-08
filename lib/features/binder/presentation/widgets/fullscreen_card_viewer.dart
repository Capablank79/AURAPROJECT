import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import 'holo_foil_card_widget.dart';

Future<void> showFullscreenCardViewer(
  BuildContext context, {
  required ItemModel item,
  required String imageUrl,
  required bool showFoil,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _FullscreenCardViewer(
        item: item,
        imageUrl: imageUrl,
        showFoil: showFoil,
      ),
    ),
  );
}

class _FullscreenCardViewer extends ConsumerWidget {
  const _FullscreenCardViewer({
    required this.item,
    required this.imageUrl,
    required this.showFoil,
  });

  final ItemModel item;
  final String imageUrl;
  final bool showFoil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatUsd = ref.watch(formatUsdProvider);
    final langCode = Localizations.localeOf(context).languageCode;
    final expansion =
        (item.metadata['expansion'] ?? item.metadata['set_name'])?.toString();
    final oracleText =
        (item.metadata['oracleText'] ?? item.metadata['oracle_text'])
            ?.toString();
    final printedText =
        (item.metadata['printedText'] ?? item.metadata['printed_text'])
            ?.toString();
    final flavorText =
        (item.metadata['flavorText'] ?? item.metadata['flavor_text'])
            ?.toString();
    final description = (langCode != 'en' &&
            printedText != null &&
            printedText.trim().isNotEmpty)
        ? printedText
        : (oracleText != null && langCode != 'en'
            ? (TcgTextTranslator.fallbackTranslate(oracleText, langCode) ??
                oracleText)
            : oracleText);

    final nameParts = TcgTextTranslator.splitDisplayCardName(
      name: item.name,
      metadata: item.metadata,
      langCode: langCode,
    );

    return Scaffold(
      backgroundColor: AuraColors.obsidianVoid,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              nameParts.primary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            if (nameParts.secondary != null)
              Text(
                nameParts.secondary!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AuraColors.silverMuted,
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: HolographicTiltWrapper(
                  enabled: showFoil,
                  builder: (context, tiltX, tiltY, _) {
                    return InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: AspectRatio(
                          aspectRatio: 0.714,
                          child: RepaintBoundary(
                            child: Transform(
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0014)
                                ..rotateX(tiltX)
                                ..rotateY(tiltY),
                              alignment: Alignment.center,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: HoloFoilImageEffect(
                                      enabled: showFoil,
                                      tiltX: tiltX,
                                      tiltY: tiltY,
                                      child: imageUrl.startsWith('mock://')
                                          ? AuraCardCrestPlaceholder(
                                              name: item.name,
                                            )
                                          : AuraCardImage(
                                              imageUrl: imageUrl,
                                              fallbackImageUrl: item
                                                  .metadata['fallbackImageUrl']
                                                  ?.toString(),
                                              fit: BoxFit.contain,
                                              placeholder:
                                                  AuraCardCrestPlaceholder(
                                                name: item.name,
                                              ),
                                            ),
                                    ),
                                  ),
                                  if (showFoil)
                                    HoloFoilSpecularLayer(
                                      tiltX: tiltX,
                                      tiltY: tiltY,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: AuraColors.smokedCharcoal.withValues(alpha: 0.94),
                border: Border(
                  top: BorderSide(
                    color: AuraColors.champagneGold.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (expansion != null && expansion.isNotEmpty)
                        Expanded(
                          child: Text(
                            expansion,
                            style: const TextStyle(
                              color: AuraColors.silverMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (item.estimatedPrice != null)
                        Text(
                          formatUsd(item.estimatedPrice!),
                          style: const TextStyle(
                            color: AuraColors.solarGold,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                  if ((description != null && description.trim().isNotEmpty) ||
                      (flavorText != null && flavorText.trim().isNotEmpty)) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 130),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (description != null &&
                                description.trim().isNotEmpty)
                              Text(
                                description,
                                style: const TextStyle(
                                  color: AuraColors.pureWhite,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            if (flavorText != null &&
                                flavorText.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                flavorText,
                                style: const TextStyle(
                                  color: AuraColors.silverMuted,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
