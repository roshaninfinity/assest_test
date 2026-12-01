import '../../../core/permissions/role_permissions.dart';
import 'work_order_entity.dart';

/// Result of validating a proposed work-order transition.
class TransitionCheck {
  final bool allowed;
  final String? reason;

  const TransitionCheck.allow() : allowed = true, reason = null;
  const TransitionCheck.deny(this.reason) : allowed = false;
}

/// Explicit workflow transition rules for maintenance work orders.
///
/// Implements the lifecycle from TEST_PLAN.md:
/// Reported -> Assigned -> In Progress -> Completed -> Verified -> Closed
/// plus controlled rework back from Completed/Verified -> In Progress.
class WorkOrderRules {
  const WorkOrderRules._();

  static const Map<WorkOrderStatus, List<WorkOrderStatus>> _legalTargets = {
    WorkOrderStatus.reported: [WorkOrderStatus.assigned],
    WorkOrderStatus.assigned: [WorkOrderStatus.inProgress, WorkOrderStatus.reported],
    WorkOrderStatus.inProgress: [WorkOrderStatus.completed, WorkOrderStatus.assigned],
    WorkOrderStatus.completed: [WorkOrderStatus.verified, WorkOrderStatus.inProgress],
    WorkOrderStatus.verified: [WorkOrderStatus.closed, WorkOrderStatus.inProgress],
    WorkOrderStatus.closed: [],
  };

  static List<WorkOrderStatus> legalNextStatuses(WorkOrderStatus current) =>
      _legalTargets[current] ?? const [];

  static TransitionCheck validateTransition({
    required WorkOrder order,
    required WorkOrderStatus target,
    required UserRole actorRole,
    String? resolutionNote,
  }) {
    if (order.status == target) {
      return const TransitionCheck.deny('Work order is already in this status.');
    }

    final allowedTargets = legalNextStatuses(order.status);
    if (!allowedTargets.contains(target)) {
      return TransitionCheck.deny(
        'Invalid workflow transition: ${order.status.label} → ${target.label}. '
        'Allowed next steps: ${allowedTargets.isEmpty ? "None (terminal state)" : allowedTargets.map((s) => s.label).join(", ")}.',
      );
    }

    // Role checks
    switch (target) {
      case WorkOrderStatus.assigned:
      case WorkOrderStatus.reported:
        if (!RolePermissions.canAssignWorkOrder(actorRole)) {
          return TransitionCheck.deny(
            '${actorRole.label} cannot assign or unassign work orders (requires Clinical Engineer).',
          );
        }
      case WorkOrderStatus.inProgress:
      case WorkOrderStatus.completed:
        if (!RolePermissions.canExecuteWorkOrder(actorRole)) {
          return TransitionCheck.deny(
            '${actorRole.label} cannot execute or complete technical work orders.',
          );
        }
      case WorkOrderStatus.verified:
      case WorkOrderStatus.closed:
        if (!RolePermissions.canVerifyOrCloseWorkOrder(actorRole)) {
          return TransitionCheck.deny(
            '${actorRole.label} cannot verify or close work orders (requires Clinical Engineer sign-off).',
          );
        }
    }

    // Field validation rules
    if (target == WorkOrderStatus.assigned &&
        (order.assignedTo.trim().isEmpty || order.assignedTo == 'Unassigned')) {
      return const TransitionCheck.deny(
        'Assign a technician or team before moving to Assigned.',
      );
    }

    if (target == WorkOrderStatus.completed) {
      final effectiveResolution = (resolutionNote ?? order.resolution).trim();
      if (effectiveResolution.length < 8) {
        return const TransitionCheck.deny(
          'Enter at least 8 characters of resolution notes before marking Completed.',
        );
      }
    }

    return const TransitionCheck.allow();
  }
}
