import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/demo_seed.dart';
import '../../core/offline/offline_queue.dart';
import '../../core/state/scenario_controller.dart';
import '../../core/state/session_provider.dart';
import '../../core/widgets/demo_dialogs.dart';
import '../../features/assets/presentation/pages/asset_register_page.dart';
import '../../features/calibration/presentation/pages/calibration_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/documents/presentation/pages/documents_page.dart';
import '../../features/inspections/presentation/pages/inspection_page.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/inventory/presentation/providers/inventory_provider.dart';
import '../../features/risk/presentation/pages/risk_reports_page.dart';
import '../../features/stress_test/presentation/pages/stress_test_page.dart';
import '../../features/work_orders/presentation/pages/work_orders_page.dart';
import '../../features/work_orders/presentation/providers/work_orders_provider.dart';
import '../router/app_nav.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 880;
    final section = ref.watch(currentSectionProvider);
    final role = ref.watch(currentRoleProvider);
    final facility = ref.watch(currentFacilityProvider);
    final netMode = ref.watch(networkModeProvider);
    final offlineCount = ref.watch(offlineQueueProvider).length;
    final activeScenario = ref.watch(activeScenarioProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: narrow ? 4 : 16,
        title: const Row(
          children: [
            Icon(Icons.local_hospital_rounded, size: 22),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Hospital Asset Lifecycle • Demo',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (!narrow) ...[
            SizedBox(
              width: 215,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: facility,
                  isExpanded: true,
                  items: DemoSeed.facilities
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: Text(
                            f,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(currentFacilityProvider.notifier).state = v;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          ActionChip(
            avatar: const Icon(Icons.person_outline, size: 16),
            label: Text(role.shortName),
            tooltip: 'Switch Demo Role (${role.label})',
            onPressed: () => showRolePermissionsDialog(context, ref),
          ),
          const SizedBox(width: 6),
          ActionChip(
            avatar: Icon(
              netMode == NetworkSimulationMode.online
                  ? Icons.cloud_done_outlined
                  : netMode == NetworkSimulationMode.offline
                      ? Icons.wifi_off_rounded
                      : Icons.warning_amber_rounded,
              size: 16,
              color: netMode == NetworkSimulationMode.online
                  ? Colors.green
                  : netMode == NetworkSimulationMode.failing
                      ? Colors.red
                      : Colors.amber.shade800,
            ),
            label: Text(
              offlineCount > 0 ? '${netMode.name} ($offlineCount)' : netMode.name,
            ),
            tooltip: 'Network & Offline Simulator',
            onPressed: () => showNetworkSimulationDialog(context, ref),
          ),
          const SizedBox(width: 6),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: Text(narrow ? 'Demo' : 'Scenarios'),
            onPressed: () => showScenarioLauncherDialog(context, ref),
          ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      drawer: narrow ? const Drawer(child: _NavigationSidebar(inDrawer: true)) : null,
      body: Column(
        children: [
          if (activeScenario != null)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.7),
              leading: const Icon(Icons.auto_awesome_rounded),
              content: Text(
                activeScenario.bannerText,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              actions: [
                TextButton(
                  onPressed: () => ScenarioController.resetAllDemoData(ref),
                  child: const Text('Reset Demo'),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(activeScenarioProvider.notifier).state = null,
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          Expanded(
            child: Row(
              children: [
                if (!narrow)
                  Container(
                    width: 244,
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    child: const _NavigationSidebar(inDrawer: false),
                  ),
                Expanded(child: _buildPage(section)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(AppSection section) => switch (section) {
        AppSection.dashboard => const DashboardPage(),
        AppSection.assets => const AssetRegisterPage(),
        AppSection.workOrders => const WorkOrdersPage(),
        AppSection.inspections => const InspectionPage(),
        AppSection.calibration => const CalibrationPage(),
        AppSection.inventory => const InventoryPage(),
        AppSection.documents => const DocumentsPage(),
        AppSection.riskReports => const RiskReportsPage(),
        AppSection.stressTest => const StressTestPage(),
      };
}

class _NavigationSidebar extends ConsumerWidget {
  final bool inDrawer;
  const _NavigationSidebar({required this.inDrawer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(currentSectionProvider);
    final openWoCount = ref
        .watch(facilityWorkOrdersProvider)
        .where((w) => !w.isClosedOrVerified)
        .length;
    final lowStockCount = ref
        .watch(inventoryProvider)
        .where((p) => p.isLowStock || p.isOutOfStock)
        .length;
    final offlineCount = ref.watch(offlineQueueProvider).length;
    final facility = ref.watch(currentFacilityProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      children: [
        if (inDrawer) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: DropdownButtonFormField<String>(
              initialValue: facility,
              decoration: const InputDecoration(labelText: 'Campus / Facility'),
              items: DemoSeed.facilities
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(currentFacilityProvider.notifier).state = v;
                }
              },
            ),
          ),
          const Divider(),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: Text(
            'LIFECYCLE MODULES',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final s in AppSection.values)
          Builder(
            builder: (context) {
              final badge = switch (s) {
                AppSection.workOrders => openWoCount > 0 ? '$openWoCount' : null,
                AppSection.inventory => lowStockCount > 0 ? '$lowStockCount' : null,
                AppSection.inspections => offlineCount > 0 ? '$offlineCount' : null,
                _ => null,
              };
              final isSelected = active == s;
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  selected: isSelected,
                  selectedTileColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withValues(alpha: 0.55),
                  leading: Icon(s.icon, size: 20),
                  title: Text(
                    s.label,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  trailing: badge != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        )
                      : null,
                  onTap: () {
                    ref.read(currentSectionProvider.notifier).state = s;
                    if (inDrawer) Navigator.pop(context);
                  },
                ),
              );
            },
          ),
        const Divider(height: 24),
        const ListTile(
          dense: true,
          leading: Icon(Icons.info_outline, size: 18),
          title: Text('Static In-Memory Demo', style: TextStyle(fontSize: 12.5)),
          subtitle: Text(
            'Realistic hospital dummy data, RBAC & simulated offline sync.',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
