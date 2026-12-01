import '../../features/assets/domain/asset_entity.dart';

/// Deterministic synthetic dataset generator to validate TEST_PLAN.md Section A
/// (1,000+ simulated assets with zero UI jank via pagination & filtering).
class SyntheticAssetGenerator {
  const SyntheticAssetGenerator._();

  static const _templates = [
    ('Infusion Pump', 'Medical Device', 'BD Alaris', 'GP Plus', RiskClass.high, AssetCriticality.lifeSupport, 4200.0),
    ('Patient Monitor', 'Medical Device', 'Philips', 'IntelliVue MX500', RiskClass.high, AssetCriticality.missionCritical, 14500.0),
    ('ICU Ventilator', 'Medical Device', 'Dräger', 'Savina 300', RiskClass.critical, AssetCriticality.lifeSupport, 38000.0),
    ('Portable X-Ray', 'Imaging', 'Fujifilm', 'FDR Go PLUS', RiskClass.high, AssetCriticality.missionCritical, 112000.0),
    ('Ultrasound System', 'Imaging', 'GE HealthCare', 'Logiq E10', RiskClass.medium, AssetCriticality.clinicalSupport, 76000.0),
    ('Microplate Reader', 'Laboratory', 'BioTek', 'Synergy H1', RiskClass.medium, AssetCriticality.clinicalSupport, 24000.0),
    ('Biosafety Cabinet', 'Laboratory', 'Thermo Fisher', '1300 Series A2', RiskClass.high, AssetCriticality.missionCritical, 15800.0),
    ('Medical Air Compressor', 'Facilities', 'BeaconMedaes', 'Scroll Duplex', RiskClass.critical, AssetCriticality.lifeSupport, 49000.0),
    ('Telemetry Access Point', 'IT & Telemetry', 'Cisco', 'Catalyst 9130AX', RiskClass.low, AssetCriticality.clinicalSupport, 1800.0),
    ('Syringe Driver', 'Medical Device', 'Fresenius Kabi', 'Agilia SP', RiskClass.high, AssetCriticality.lifeSupport, 2900.0),
  ];

  static const _departments = [
    'ICU',
    'Emergency',
    'Cardiology',
    'Operating Theatre',
    'Radiology',
    'Pathology Lab',
    'CSSD',
    'Facilities',
    'Outpatient Cardiology',
    'IT Infrastructure',
  ];

  static const _facilities = [
    'Metro General Hospital',
    'St. Jude Cardiac Annex',
  ];

  static const _custodians = [
    'R. Kapoor, RN',
    'Dr. K. Menon',
    'S. Iyer, RN',
    'B. Joseph (Lab Tech)',
    'K. Patel (Facilities)',
    'L. Chen (Imaging Eng)',
  ];

  static List<Asset> generate({int count = 1500, int startIndex = 100}) {
    final now = DateTime.now();
    return List<Asset>.generate(count, (i) {
      final tpl = _templates[i % _templates.length];
      final dept = _departments[(i * 3) % _departments.length];
      final facility = _facilities[i % _facilities.length];
      final custodian = _custodians[(i * 7) % _custodians.length];
      final numCode = (startIndex + i).toString().padLeft(4, '0');
      final prefix = switch (tpl.$2) {
        'Medical Device' => 'MED',
        'Imaging' => 'IMG',
        'Laboratory' => 'LAB',
        'Facilities' => 'FAC',
        _ => 'IT',
      };

      final status = switch (i % 19) {
        0 => AssetStatus.underRepair,
        3 => AssetStatus.pmDue,
        17 => AssetStatus.quarantined,
        _ => AssetStatus.inService,
      };

      final pmOffsetDays = ((i * 17) % 140) - 18; // Some overdue, some due soon, most future
      final acquiredDaysAgo = 200 + ((i * 23) % 1800);

      return Asset(
        id: 'syn-$numCode',
        assetTag: '$prefix-$numCode',
        name: '${tpl.$3} ${tpl.$1} #${i + 1}',
        category: tpl.$2,
        manufacturer: tpl.$3,
        model: tpl.$4,
        serialNumber: 'SN-SYN-${100000 + i}',
        facility: facility,
        building: facility == 'Metro General Hospital'
            ? 'Tower ${(i % 3) == 0 ? "A" : (i % 3) == 1 ? "B" : "C"}'
            : 'Cardiac Wing',
        floor: '${(i % 5) + 1}F',
        department: dept,
        location: 'Zone ${(i % 12) + 1}',
        custodian: custodian,
        status: status,
        riskClass: tpl.$5,
        criticality: tpl.$6,
        acquisitionDate: now.subtract(Duration(days: acquiredDaysAgo)),
        commissioningDate: now.subtract(Duration(days: acquiredDaysAgo - 7)),
        warrantyEnd: now.add(Duration(days: 365 - (acquiredDaysAgo % 500))),
        serviceContractEnd: now.add(Duration(days: 180 + (i % 400))),
        lastMaintenanceDate: now.subtract(Duration(days: 30 + (i % 150))),
        nextMaintenanceDate: now.add(Duration(days: pmOffsetDays)),
        purchaseCostUsd: tpl.$7,
        lifecycleEvents: [
          LifecycleEvent(
            id: 'syn-le-$i',
            date: now.subtract(Duration(days: acquiredDaysAgo - 7)),
            stage: 'Commissioning',
            title: 'Bulk Fleet Acceptance Verified',
            actor: 'Clinical Engineering',
            notes: 'Synthetic stress-test asset record #$numCode.',
          ),
        ],
      );
    });
  }
}
