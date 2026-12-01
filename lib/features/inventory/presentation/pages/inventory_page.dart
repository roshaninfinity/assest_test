import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../work_orders/presentation/providers/work_orders_provider.dart';
import '../providers/inventory_provider.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parts = ref.watch(inventoryProvider);
    final role = ref.watch(currentRoleProvider);
    final canManage = RolePermissions.canManageInventory(role);
    final openOrders = ref
        .watch(workOrdersProvider)
        .where((w) => !w.isClosedOrVerified)
        .toList();

    final lowOrOut = parts.where((p) => p.isLowStock || p.isOutOfStock).length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Critical Spare Parts & Consumables',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${parts.length} tracked SKUs • $lowOrOut below reorder threshold',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (!canManage)
                StatusPill(
                  label: 'Read-Only (${role.shortName})',
                  color: Colors.blueGrey,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.builder(
              itemCount: parts.length,
              itemBuilder: (context, idx) {
                final p = parts[idx];
                final stockColor = p.isOutOfStock
                    ? const Color(0xFFC62828)
                    : p.isLowStock
                        ? const Color(0xFFD9822B)
                        : const Color(0xFF1F8A5B);
                final stockLabel = p.isOutOfStock
                    ? 'OUT OF STOCK'
                    : p.isLowStock
                        ? 'LOW STOCK'
                        : 'IN STOCK';

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 440,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    p.sku,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                  StatusPill(label: stockLabel, color: stockColor),
                                  Text(
                                    '\$${p.unitCostUsd.toStringAsFixed(0)}/unit',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Compatible: ${p.compatibleModels} • ${p.warehouseLocation}\n'
                                'Supplier: ${p.supplier} • Reorder Point: ${p.reorderPoint}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              children: [
                                Text(
                                  '${p.quantityOnHand}',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: stockColor,
                                  ),
                                ),
                                const Text('On Hand', style: TextStyle(fontSize: 11)),
                              ],
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.remove_circle_outline, size: 17),
                              label: const Text('Issue (-1)'),
                              onPressed: canManage && p.quantityOnHand > 0
                                  ? () {
                                      ref
                                          .read(inventoryProvider.notifier)
                                          .adjustStock(
                                            p.id,
                                            -1,
                                            reason: openOrders.isNotEmpty
                                                ? 'Issued to ${openOrders.first.id}'
                                                : 'Bench consumption',
                                          );
                                      if (openOrders.isNotEmpty) {
                                        ref
                                            .read(workOrdersProvider.notifier)
                                            .attachConsumedPart(
                                              openOrders.first.id,
                                              '${p.name} (${p.sku})',
                                            );
                                      }
                                    }
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonalIcon(
                              icon: const Icon(Icons.add_box_outlined, size: 17),
                              label: const Text('Restock (+5)'),
                              onPressed: canManage
                                  ? () => ref
                                      .read(inventoryProvider.notifier)
                                      .adjustStock(
                                        p.id,
                                        5,
                                        reason: 'Vendor replenishment PO',
                                      )
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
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
