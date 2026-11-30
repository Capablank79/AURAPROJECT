import 'package:aura_deck/features/catalog/data/catalog_repository.dart';
import 'package:aura_deck/features/catalog/providers/provisional_deck_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CatalogResult makeCard(String name, double price) => CatalogResult(
    externalId: name.toLowerCase().replaceAll(' ', '_'),
    name: name,
    imageUrl: 'https://example.com/$name.png',
    collectionCode: 'magic',
    sourceType: 'api_scryfall',
    metadata: const {},
    estimatedPrice: price,
  );

  test('ProvisionalDeckController agrega, acumula, actualiza y limpia', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(provisionalDeckProvider.notifier);
    notifier.setTitle('Mi Commander');
    notifier.setGameType('magic');

    notifier.addScannedCard(makeCard('Sol Ring', 2.5));
    notifier.addScannedCard(makeCard('Sol Ring', 2.5));
    notifier.addScannedCard(makeCard('Lightning Bolt', 1.25));

    var state = container.read(provisionalDeckProvider);
    expect(state.title, 'Mi Commander');
    expect(state.entries.length, 2);
    expect(state.totalCards, 3);
    expect(state.totalEstimatedUsd, closeTo(6.25, 0.001));

    notifier.updateQuantity(0, -1);
    state = container.read(provisionalDeckProvider);
    expect(state.totalCards, 2);
    expect(state.totalEstimatedUsd, closeTo(3.75, 0.001));

    notifier.updateQuantity(0, -1);
    state = container.read(provisionalDeckProvider);
    expect(state.entries.length, 1);
    expect(state.entries.first.name, 'Lightning Bolt');

    notifier.clear();
    state = container.read(provisionalDeckProvider);
    expect(state.entries, isEmpty);
    expect(state.totalCards, 0);
  });
}
