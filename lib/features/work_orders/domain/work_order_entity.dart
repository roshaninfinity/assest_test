enum WorkOrderType {
  preventive('Preventive'),
  corrective('Corrective'),
  inspection('Inspection'),
  calibration('Calibration');

  const WorkOrderType(this.label);
  final String label;
}

enum WorkOrderPriority {
  critical('Critical', 4),
  high('High', 3),
  medium('Medium', 2),
  low('Low', 1);

  const WorkOrderPriority(this.label, this.weight);
  final String label;
  final int weight;
}

enum WorkOrderStatus {
  reported('Reported'),
  assigned('Assigned'),
  inProgress('In Progress'),
  completed('Completed'),
  verified('Verified'),
  closed('Closed');

  const WorkOrderStatus(this.label);
  final String label;
}

class WorkOrderAuditEntry {
  final DateTime timestamp;
  final String actor;
  final String action;
  final String note;

  const WorkOrderAuditEntry({
    required this.timestamp,
    required this.actor,
    required this.action,
    required this.note,
  });
}

class WorkOrder {
  final String id;
  final String assetId;
  final String assetTag;
  final String assetName;
  final String facility;
  final String department;
  final WorkOrderType type;
  final WorkOrderPriority priority;
  final WorkOrderStatus status;
  final DateTime reportedAt;
  final DateTime dueAt;
  final String reportedBy;
  final String assignedTo;
  final String description;
  final String resolution;
  final DateTime? completedAt;
  final String? verifiedBy;
  final double estimatedHours;
  final List<String> consumedParts;
  final List<WorkOrderAuditEntry> auditEvents;

  const WorkOrder({
    required this.id,
    required this.assetId,
    required this.assetTag,
    required this.assetName,
    required this.facility,
    required this.department,
    required this.type,
    required this.priority,
    required this.status,
    required this.reportedAt,
    required this.dueAt,
    required this.reportedBy,
    required this.assignedTo,
    required this.description,
    required this.resolution,
    required this.completedAt,
    required this.verifiedBy,
    required this.estimatedHours,
    required this.consumedParts,
    required this.auditEvents,
  });

  bool get isClosedOrVerified =>
      status == WorkOrderStatus.verified || status == WorkOrderStatus.closed;

  bool get isOverdue =>
      status != WorkOrderStatus.completed &&
      status != WorkOrderStatus.verified &&
      status != WorkOrderStatus.closed &&
      dueAt.isBefore(DateTime.now());

  WorkOrder copyWith({
    String? id,
    String? assetId,
    String? assetTag,
    String? assetName,
    String? facility,
    String? department,
    WorkOrderType? type,
    WorkOrderPriority? priority,
    WorkOrderStatus? status,
    DateTime? reportedAt,
    DateTime? dueAt,
    String? reportedBy,
    String? assignedTo,
    String? description,
    String? resolution,
    DateTime? completedAt,
    String? verifiedBy,
    double? estimatedHours,
    List<String>? consumedParts,
    List<WorkOrderAuditEntry>? auditEvents,
  }) {
    return WorkOrder(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      assetTag: assetTag ?? this.assetTag,
      assetName: assetName ?? this.assetName,
      facility: facility ?? this.facility,
      department: department ?? this.department,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      reportedAt: reportedAt ?? this.reportedAt,
      dueAt: dueAt ?? this.dueAt,
      reportedBy: reportedBy ?? this.reportedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      description: description ?? this.description,
      resolution: resolution ?? this.resolution,
      completedAt: completedAt ?? this.completedAt,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      consumedParts: consumedParts ?? this.consumedParts,
      auditEvents: auditEvents ?? this.auditEvents,
    );
  }
}
