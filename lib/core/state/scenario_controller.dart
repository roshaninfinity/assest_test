import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_nav.dart';
import '../../features/assets/presentation/providers/assets_provider.dart';
import '../../features/calibration/presentation/providers/calibration_provider.dart';
import '../../features/documents/presentation/providers/documents_provider.dart';
import '../../features/inspections/presentation/providers/inspections_provider.dart';
import '../../features/inventory/presentation/providers/inventory_provider.dart';
import '../../features/risk/presentation/providers/risk_provider.dart';
import '../../features/stress_test/presentation/providers/stress_test_provider.dart';
import '../../features/work_orders/presentation/providers/work_orders_provider.dart';
import '../data/demo_seed.dart';
import '../offline/offline_queue.dart';
import '../permissions/role_permissions.dart';
import 'session_provider.dart';

/// Coordinates guided real-world demo scenarios and full demo resets across feature providers.
class ScenarioController {
  const ScenarioController._();

  static void launchScenario(WidgetRef ref, DemoScenario scenario) {
    ref.read(activeScenarioProvider.notifier).state = scenario;
    ref.read(currentRoleProvider.notifier).state = scenario.recommendedRole;
    ref.read(currentFacilityProvider.notifier).state = 'All Facilities';

    switch (scenario) {
      case DemoScenario.icuVentilatorFailure:
        ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.online;
        ref.read(assetsProvider.notifier).toggleSyntheticDataset(false);
        ref.read(currentSectionProvider.notifier).state = AppSection.workOrders;

      case DemoScenario.defibInspectionAutoWo:
        ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.online;
        ref.read(inspectionsProvider.notifier)
          ..selectTemplate('tpl-defib-daily')
          ..selectAsset('ast-004');
        ref.read(currentSectionProvider.notifier).state = AppSection.inspections;

      case DemoScenario.complianceAuditQuarantine:
        ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.online;
        ref.read(currentSectionProvider.notifier).state = AppSection.documents;

      case DemoScenario.largeFleetStressTest:
        ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.online;
        ref.read(assetsProvider.notifier)
          ..clearAllFilters()
          ..toggleSyntheticDataset(true);
        ref.read(currentSectionProvider.notifier).state = AppSection.assets;

      case DemoScenario.offlineFieldSync:
        ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.offline;
        ref.read(inspectionsProvider.notifier)
          ..selectTemplate('tpl-vent-pm')
          ..selectAsset('ast-001');
        ref.read(currentSectionProvider.notifier).state = AppSection.inspections;
    }
  }

  static void resetAllDemoData(WidgetRef ref) {
    ref.read(activeScenarioProvider.notifier).state = null;
    ref.read(currentRoleProvider.notifier).state = UserRole.clinicalEngineer;
    ref.read(currentFacilityProvider.notifier).state = 'All Facilities';
    ref.read(networkModeProvider.notifier).state = NetworkSimulationMode.online;
    ref.read(offlineQueueProvider.notifier).clearAll();
    ref.read(auditLogProvider.notifier).reset(DemoSeed.buildInitialAuditEvents());

    ref.read(assetsProvider.notifier).resetToSeed();
    ref.read(workOrdersProvider.notifier).resetToSeed();
    ref.read(inspectionsProvider.notifier).resetToSeed();
    ref.read(calibrationProvider.notifier).resetToSeed();
    ref.read(inventoryProvider.notifier).resetToSeed();
    ref.read(documentsProvider.notifier).resetToSeed();
    ref.read(riskProvider.notifier).resetToSeed();
    ref.read(stressTestProvider.notifier).reset();
  }
}
