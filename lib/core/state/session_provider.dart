import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_nav.dart';
import '../audit/audit_log.dart';
import '../data/demo_seed.dart';
import '../offline/offline_queue.dart';
import '../permissions/role_permissions.dart';

/// Guided real-world hospital demo scenarios for stakeholders & walkthroughs.
enum DemoScenario {
  icuVentilatorFailure(
    id: 'icu_vent',
    title: 'ICU Ventilator Failure Response',
    subtitle: 'Life-support breakdown, spare part issue & CE verification',
    bannerText:
        'Scenario 1 Active: MED-0003 (Dräger Evita V800) failed expiratory flow sensor in ICU Room 302. '
        'Advance WO-1042 through Completed → Verified → Closed as Clinical Engineer.',
    targetSection: AppSection.workOrders,
    highlightAssetTag: 'MED-0003',
    recommendedRole: UserRole.clinicalEngineer,
  ),
  defibInspectionAutoWo(
    id: 'defib_insp',
    title: 'Failed Check → Auto Work Order',
    subtitle: 'Run Crash Cart Defibrillator check & auto-trigger repair WO',
    bannerText:
        'Scenario 2 Active: Run Crash Cart Defibrillator Readiness Check on MED-0006. '
        'Mark a question Failed to see conditional follow-up & automatic Corrective Work Order creation.',
    targetSection: AppSection.inspections,
    highlightAssetTag: 'MED-0006',
    recommendedRole: UserRole.departmentNurse,
  ),
  complianceAuditQuarantine(
    id: 'audit_quarantine',
    title: 'Safety Recall & Compliance Audit',
    subtitle: 'Inspect FSN quarantine, expired certs & RBAC read-only view',
    bannerText:
        'Scenario 3 Active: Acting as Compliance Auditor (read-only). Review restricted Field Safety Notice DOC-703, '
        'expired calibration certs, and immutable audit trails.',
    targetSection: AppSection.documents,
    highlightAssetTag: 'MED-0029',
    recommendedRole: UserRole.complianceAuditor,
  ),
  largeFleetStressTest(
    id: 'fleet_1500',
    title: '1,500+ Fleet Scale Stress Test',
    subtitle: 'Generate 1,500 synthetic multi-campus assets with pagination',
    bannerText:
        'Scenario 4 Active: Loaded 1,515 hospital assets across 2 campuses. Test instant search, multi-facet filters, '
        'column sorting, pagination, and bulk actions.',
    targetSection: AppSection.assets,
    highlightAssetTag: null,
    recommendedRole: UserRole.clinicalEngineer,
  ),
  offlineFieldSync(
    id: 'offline_sync',
    title: 'Offline Field Inspection & Sync',
    subtitle: 'Queue inspections in basement plant room, then reconnect & sync',
    bannerText:
        'Scenario 5 Active: Network set to Offline Field Mode. Submit an inspection to queue it locally, '
        'then switch back to Online in the top bar or Stress Lab to sync.',
    targetSection: AppSection.inspections,
    highlightAssetTag: 'FAC-0011',
    recommendedRole: UserRole.biomedTech,
  );

  const DemoScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.bannerText,
    required this.targetSection,
    required this.highlightAssetTag,
    required this.recommendedRole,
  });

  final String id;
  final String title;
  final String subtitle;
  final String bannerText;
  final AppSection targetSection;
  final String? highlightAssetTag;
  final UserRole recommendedRole;
}

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
final currentSectionProvider = StateProvider<AppSection>((ref) => AppSection.dashboard);
final currentRoleProvider = StateProvider<UserRole>((ref) => UserRole.clinicalEngineer);
final currentFacilityProvider = StateProvider<String>((ref) => 'All Facilities');
final networkModeProvider = StateProvider<NetworkSimulationMode>((ref) => NetworkSimulationMode.online);
final activeScenarioProvider = StateProvider<DemoScenario?>((ref) => null);

final offlineQueueProvider =
    StateNotifierProvider<OfflineQueueNotifier, List<QueuedOfflineAction>>(
  (ref) => OfflineQueueNotifier(),
);

final auditLogProvider = StateNotifierProvider<AuditLogNotifier, List<AuditEvent>>(
  (ref) => AuditLogNotifier(DemoSeed.buildInitialAuditEvents()),
);
