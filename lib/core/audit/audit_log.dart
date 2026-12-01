import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable audit trail entry recording who performed what action and when.
class AuditEvent {
  final String id;
  final DateTime timestamp;
  final String actor;
  final String roleLabel;
  final String action;
  final String entityType;
  final String entityId;
  final String details;

  const AuditEvent({
    required this.id,
    required this.timestamp,
    required this.actor,
    required this.roleLabel,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.details,
  });
}

class AuditLogNotifier extends StateNotifier<List<AuditEvent>> {
  AuditLogNotifier(super.initial);

  void record({
    required String actor,
    required String roleLabel,
    required String action,
    required String entityType,
    required String entityId,
    required String details,
  }) {
    final event = AuditEvent(
      id: 'AUD-${DateTime.now().millisecondsSinceEpoch}-${state.length + 1}',
      timestamp: DateTime.now(),
      actor: actor,
      roleLabel: roleLabel,
      action: action,
      entityType: entityType,
      entityId: entityId,
      details: details,
    );
    state = [event, ...state];
  }

  void reset(List<AuditEvent> initial) {
    state = initial;
  }
}
