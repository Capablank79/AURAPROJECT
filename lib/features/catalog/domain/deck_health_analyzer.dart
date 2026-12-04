import 'dart:math';

import '../../../core/models/deck_model.dart';
import '../providers/deck_providers.dart';
import 'deck_blueprint.dart';

class DeckHealthReport {
  const DeckHealthReport({
    required this.manaCurve,
    required this.averageCost,
    required this.resourceCount,
    required this.spellCount,
    required this.ownedCount,
    required this.totalRequiredCount,
    required this.ownedValueUsd,
    required this.missingValueUsd,
  });

  final Map<int, int> manaCurve;
  final double averageCost;
  final int resourceCount;
  final int spellCount;
  final int ownedCount;
  final int totalRequiredCount;
  final double ownedValueUsd;
  final double missingValueUsd;

  double get ownershipRatio =>
      totalRequiredCount == 0 ? 0 : (ownedCount / totalRequiredCount).clamp(0, 1);
}

abstract final class DeckHealthAnalyzer {
  static DeckHealthReport analyze(
    DeckModel deck,
    DeckInventoryMatch inventory, {
    DeckFormatKind? formatOverride,
  }) {
    final format =
        formatOverride ?? DeckBlueprintRegistry.resolveFormat(deck.gameType, deck.format);
    final curve = <int, int>{for (var i = 0; i <= 6; i++) i: 0};

    var resourceCount = 0;
    var spellCount = 0;
    var totalSpellCost = 0;
    var ownedTotal = 0;
    var totalRequired = 0;
    var ownedUsd = 0.0;
    var missingUsd = 0.0;

    final remainingOwnedByName = <String, int>{};

    for (final entry in deck.entries) {
      final key = entry.name.trim().toLowerCase();
      remainingOwnedByName.putIfAbsent(key, () => inventory.lookup(entry.name).length);

      final role = entry.role ?? DeckBlueprintRegistry.inferRole(entry.name, format);
      if (!entry.isSideboard) {
        if (role == 'land' || role == 'energy') {
          resourceCount += entry.quantity;
        } else {
          spellCount += entry.quantity;
          if (role != 'commander') {
            final bucket = entry.cost.clamp(0, 6);
            curve[bucket] = (curve[bucket] ?? 0) + entry.quantity;
            totalSpellCost += entry.cost * entry.quantity;
          }
        }
      }

      totalRequired += entry.quantity;
      final available = remainingOwnedByName[key] ?? 0;
      final ownedForEntry = min(entry.quantity, available);
      remainingOwnedByName[key] = max(0, available - ownedForEntry);
      final missingForEntry = entry.quantity - ownedForEntry;

      ownedTotal += ownedForEntry;
      ownedUsd += ownedForEntry * entry.estimatedUnitUsd;
      missingUsd += missingForEntry * entry.estimatedUnitUsd;
    }

    final avg = spellCount == 0 ? 0.0 : totalSpellCost / spellCount;

    return DeckHealthReport(
      manaCurve: curve,
      averageCost: avg,
      resourceCount: resourceCount,
      spellCount: spellCount,
      ownedCount: ownedTotal,
      totalRequiredCount: totalRequired,
      ownedValueUsd: ownedUsd,
      missingValueUsd: missingUsd,
    );
  }
}
