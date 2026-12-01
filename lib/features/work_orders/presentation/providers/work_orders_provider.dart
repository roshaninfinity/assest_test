import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../../assets/domain/asset_entity.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../data/in_memory_work_order_repository.dart';
import '../../domain/work_order_entity.dart';
import '../../domain/work_order_rules.dart';

final workOrderRepositoryProvider = Provider<InMemoryWorkOrderRepository>(
  (ref) => InMemoryWorkOrderRepository(),
);

class WorkOrdersNotifier extends StateNotifier<List<WorkOrder>> {
  final InMemoryWorkOrderRepository _repo;
  final Ref _ref;

  WorkOrdersNotifier(this._repo, this._ref) : super(DemoSeed.buildWorkOrders());

  String createWorkOrder({
    required Asset asset,
    required WorkOrderType type,
    required WorkOrderPriority priority,
    required String description,
    String assignedTo = 'Unassigned',
    int dueInHours = 24,
  }) {
    final role = _ref.read(currentRoleProvider);
    final nextNum = 1043 + state.length;
    final woId = 'WO-$nextNum';
    final now = DateTime.now();
    final initialStatus = assignedTo != 'Unassigned'
        ? WorkOrderStatus.assigned
        : WorkOrderStatus.reported;

    final newOrder = WorkOrder(
      id: woId,
      assetId: asset.id,
      assetTag: asset.assetTag,
      assetName: asset.name,
      facility: asset.facility,
      department: asset.department,
      type: type,
      priority: priority,
      status: initialStatus,
      reportedAt: now,
      dueAt: now.add(Duration(hours: dueInHours)),
      reportedBy: role.actorName,
      assignedTo: assignedTo,
      description: description,
      resolution: '',
      completedAt: null,
      verifiedBy: null,
      estimatedHours: 2.0,
      consumedParts: const [],
      auditEvents: [
        WorkOrderAuditEntry(
          timestamp: now,
          actor: role.actorName,
          action: initialStatus.label,
          note: description,
        ),
      ],
    );

    _repo.save(newOrder);
    state = [newOrder, ...state];

    if (type == WorkOrderType.corrective && priority.weight >= 3) {
      _ref.read(assetsProvider.notifier).updateAssetStatus(
            asset.id,
            AssetStatus.underRepair,
            note: 'Work order $woId opened (${priority.label}).',
          );
    }

    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'Created Work Order',
          entityType: 'WorkOrder',
          entityId: woId,
          details: '${type.label} (${priority.label}) for ${asset.assetTag} • ${asset.name}.',
        );

    return woId;
  }

  /// Validates and applies a status transition using WorkOrderRules.
  /// Returns null on success or an error message if blocked.
  String? transitionStatus({
    required String workOrderId,
    required WorkOrderStatus target,
    String? assignee,
    String? resolutionNote,
  }) {
    final role = _ref.read(currentRoleProvider);
    final idx = state.indexWhere((w) => w.id == workOrderId);
    if (idx == -1) return 'Work order not found.';

    var order = state[idx];
    if (assignee != null && assignee.isNotEmpty) {
      order = order.copyWith(assignedTo: assignee);
    }

    final check = WorkOrderRules.validateTransition(
      order: order,
      target: target,
      actorRole: role,
      resolutionNote: resolutionNote,
    );
    if (!check.allowed) {
      return check.reason;
    }

    final now = DateTime.now();
    final updatedResolution = (resolutionNote != null && resolutionNote.trim().isNotEmpty)
        ? resolutionNote.trim()
        : order.resolution;

    final updated = order.copyWith(
      status: target,
      resolution: updatedResolution,
      completedAt: target == WorkOrderStatus.completed ? now : order.completedAt,
      verifiedBy: target == WorkOrderStatus.verified ? role.actorName : order.verifiedBy,
      auditEvents: [
        ...order.auditEvents,
        WorkOrderAuditEntry(
          timestamp: now,
          actor: role.actorName,
          action: target.label,
          note: updatedResolution.isNotEmpty
              ? updatedResolution
              : 'Status changed to ${target.label}.',
        ),
      ],
    );

    final nextList = [...state];
    nextList[idx] = updated;
    state = nextList;
    _repo.save(updated);

    // Sync asset lifecycle when critical work order is verified/closed
    if (target == WorkOrderStatus.verified || target == WorkOrderStatus.closed) {
      _ref.read(assetsProvider.notifier).logLifecycleEvent(
            order.assetId,
            LifecycleEvent(
              id: 'le-wo-${now.millisecondsSinceEpoch}',
              date: now,
              stage: order.type == WorkOrderType.preventive
                  ? 'Preventive Maintenance'
                  : 'Repair Verified',
              title: '${order.id} ${target.label}',
              actor: role.actorName,
              notes: updatedResolution.isNotEmpty
                  ? updatedResolution
                  : 'Asset cleared to return to clinical service.',
            ),
            nextStatus: AssetStatus.inService,
          );
    }

    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'WO → ${target.label}',
          entityType: 'WorkOrder',
          entityId: order.id,
          details: '${order.assetTag} transitioned ${order.status.label} → ${target.label}.',
        );

    return null;
  }

  void attachConsumedPart(String workOrderId, String partLabel) {
    final role = _ref.read(currentRoleProvider);
    state = state.map((w) {
      if (w.id != workOrderId) return w;
      return w.copyWith(
        consumedParts: [...w.consumedParts, partLabel],
        auditEvents: [
          ...w.auditEvents,
          WorkOrderAuditEntry(
            timestamp: DateTime.now(),
            actor: role.actorName,
            action: 'Part Consumed',
            note: 'Issued $partLabel',
          ),
        ],
      );
    }).toList();
  }

  void resetToSeed() {
    _repo.resetToSeed();
    state = DemoSeed.buildWorkOrders();
  }
}

final workOrdersProvider =
    StateNotifierProvider<WorkOrdersNotifier, List<WorkOrder>>(
  (ref) => WorkOrdersNotifier(ref.watch(workOrderRepositoryProvider), ref),
);

final facilityWorkOrdersProvider = Provider<List<WorkOrder>>((ref) {
  final orders = ref.watch(workOrdersProvider);
  final facility = ref.watch(currentFacilityProvider);
  if (facility == 'All Facilities') return orders;
  return orders.where((w) => w.facility == facility).toList();
});
