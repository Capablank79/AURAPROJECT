import '../../../core/models/item_model.dart';

/// Returns available `positionIndex` slots in `0..maxSlots - 1` not occupied
/// by [existingItems].
List<int> computeFreeSlots(List<ItemModel> existingItems, int maxSlots) {
  if (maxSlots <= 0) {
    return const [];
  }
  final occupied = <int>{};
  for (final item in existingItems) {
    if (item.positionIndex >= 0 && item.positionIndex < maxSlots) {
      occupied.add(item.positionIndex);
    }
  }
  final free = <int>[];
  for (var i = 0; i < maxSlots; i++) {
    if (!occupied.contains(i)) {
      free.add(i);
    }
  }
  return free;
}
