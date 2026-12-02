# `lib/features/binder/domain/`

Domain helpers for binder slot management.

- `binder_slot_helper.dart`: `computeFreeSlots(List<ItemModel> existingItems, int maxSlots)` computes unoccupied `positionIndex` slots in `0..maxSlots - 1` for batch imports without colliding with existing pockets.
