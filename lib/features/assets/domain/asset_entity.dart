/// Lifecycle states for a hospital asset.
enum AssetStatus {
  inService('In Service'),
  underRepair('Under Repair'),
  pmDue('PM Due'),
  quarantined('Quarantined'),
  decommissioned('Decommissioned');

  const AssetStatus(this.label);
  final String label;
}

/// Risk classification aligned with clinical engineering prioritization.
enum RiskClass {
  critical('Critical', 4),
  high('High', 3),
  medium('Medium', 2),
  low('Low', 1);

  const RiskClass(this.label, this.weight);
  final String label;
  final int weight;
}

/// Operational criticality to patient care or hospital infrastructure.
enum AssetCriticality {
  lifeSupport('Life Support'),
  missionCritical('Mission Critical'),
  clinicalSupport('Clinical Support'),
  standard('Standard');

  const AssetCriticality(this.label);
  final String label;
}

/// Lifecycle milestone event on an asset's chronological history.
class LifecycleEvent {
  final String id;
  final DateTime date;
  final String stage;
  final String title;
  final String actor;
  final String notes;

  const LifecycleEvent({
    required this.id,
    required this.date,
    required this.stage,
    required this.title,
    required this.actor,
    required this.notes,
  });
}

/// Core hospital asset entity matching DATA_MODEL.md.
class Asset {
  final String id;
  final String assetTag;
  final String name;
  final String category;
  final String manufacturer;
  final String model;
  final String serialNumber;
  final String facility;
  final String building;
  final String floor;
  final String department;
  final String location;
  final String custodian;
  final AssetStatus status;
  final RiskClass riskClass;
  final AssetCriticality criticality;
  final DateTime acquisitionDate;
  final DateTime commissioningDate;
  final DateTime warrantyEnd;
  final DateTime serviceContractEnd;
  final DateTime lastMaintenanceDate;
  final DateTime nextMaintenanceDate;
  final double purchaseCostUsd;
  final List<LifecycleEvent> lifecycleEvents;

  const Asset({
    required this.id,
    required this.assetTag,
    required this.name,
    required this.category,
    required this.manufacturer,
    required this.model,
    required this.serialNumber,
    required this.facility,
    required this.building,
    required this.floor,
    required this.department,
    required this.location,
    required this.custodian,
    required this.status,
    required this.riskClass,
    required this.criticality,
    required this.acquisitionDate,
    required this.commissioningDate,
    required this.warrantyEnd,
    required this.serviceContractEnd,
    required this.lastMaintenanceDate,
    required this.nextMaintenanceDate,
    required this.purchaseCostUsd,
    required this.lifecycleEvents,
  });

  String get fullLocation => '$building • $floor • $location';

  bool get isPmOverdue => nextMaintenanceDate.isBefore(DateTime.now());

  bool get isPmDueSoon {
    final now = DateTime.now();
    return !isPmOverdue && nextMaintenanceDate.difference(now).inDays <= 30;
  }

  bool get isWarrantyActive => warrantyEnd.isAfter(DateTime.now());

  Asset copyWith({
    String? id,
    String? assetTag,
    String? name,
    String? category,
    String? manufacturer,
    String? model,
    String? serialNumber,
    String? facility,
    String? building,
    String? floor,
    String? department,
    String? location,
    String? custodian,
    AssetStatus? status,
    RiskClass? riskClass,
    AssetCriticality? criticality,
    DateTime? acquisitionDate,
    DateTime? commissioningDate,
    DateTime? warrantyEnd,
    DateTime? serviceContractEnd,
    DateTime? lastMaintenanceDate,
    DateTime? nextMaintenanceDate,
    double? purchaseCostUsd,
    List<LifecycleEvent>? lifecycleEvents,
  }) {
    return Asset(
      id: id ?? this.id,
      assetTag: assetTag ?? this.assetTag,
      name: name ?? this.name,
      category: category ?? this.category,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      facility: facility ?? this.facility,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      department: department ?? this.department,
      location: location ?? this.location,
      custodian: custodian ?? this.custodian,
      status: status ?? this.status,
      riskClass: riskClass ?? this.riskClass,
      criticality: criticality ?? this.criticality,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      commissioningDate: commissioningDate ?? this.commissioningDate,
      warrantyEnd: warrantyEnd ?? this.warrantyEnd,
      serviceContractEnd: serviceContractEnd ?? this.serviceContractEnd,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      nextMaintenanceDate: nextMaintenanceDate ?? this.nextMaintenanceDate,
      purchaseCostUsd: purchaseCostUsd ?? this.purchaseCostUsd,
      lifecycleEvents: lifecycleEvents ?? this.lifecycleEvents,
    );
  }
}
