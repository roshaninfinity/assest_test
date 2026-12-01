import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../domain/spare_part_entity.dart';

class InventoryNotifier extends StateNotifier<List<SparePart>> {
  final Ref _ref;
  InventoryNotifier(this._ref) : super(DemoSeed.buildSpareParts());

  void adjustStock(String partId, int delta, {String reason = 'Manual adjustment'}) {
    final role = _ref.read(currentRoleProvider);
    SparePart? target;
    state = state.map((p) {
      if (p.id != partId) return p;
      final nextQty = (p.quantityOnHand + delta).clamp(0, 999);
      target = p.copyWith(
        quantityOnHand: nextQty,
        lastRestocked: delta > 0 ? DateTime.now() : p.lastRestocked,
      );
      return target!;
    }).toList();

    if (target != null) {
      _ref.read(auditLogProvider.notifier).record(
            actor: role.actorName,
            roleLabel: role.label,
            action: delta >= 0 ? 'Restocked Spare Part' : 'Consumed Spare Part',
            entityType: 'Inventory',
            entityId: target!.sku,
            details: '${target!.name} (${delta >= 0 ? "+$delta" : "$delta"}) • $reason',
          );
    }
  }

  void resetToSeed() => state = DemoSeed.buildSpareParts();
}

final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, List<SparePart>>(
  (ref) => InventoryNotifier(ref),
);
