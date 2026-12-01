import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_nav.dart';
import '../../../../core/state/scenario_controller.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/charts.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/domain/asset_entity.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../../assets/presentation/widgets/asset_detail_dialog.dart';
import '../../../calibration/domain/calibration_entity.dart';
import '../../../calibration/presentation/providers/calibration_provider.dart';
import '../../../inventory/presentation/providers/inventory_provider.dart';
import '../../../work_orders/presentation/providers/work_orders_provider.dart';
import '../../../work_orders/presentation/widgets/work_order_dialogs.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assets = ref.watch(facilityAssetsProvider);
    final workOrders = ref.watch(facilityWorkOrdersProvider);
    final calibrations = ref.watch(calibrationProvider);
    final spareParts = ref.watch(inventoryProvider);
    final auditEvents = ref.watch(auditLogProvider);
    final facility = ref.watch(currentFacilityProvider);

    final inServiceCount =
        assets.where((a) => a.status == AssetStatus.inService).length;
    final underRepairCount =
        assets.where((a) => a.status == AssetStatus.underRepair).length;
    final pmDueAssets =
        assets.where((a) => a.isPmOverdue || a.isPmDueSoon || a.status == AssetStatus.pmDue).length;
    final quarantinedCount =
        assets.where((a) => a.status == AssetStatus.quarantined).length;
    final criticalAssets =
        assets.where((a) => a.riskClass == RiskClass.critical).length;

    final openWos = workOrders.where((w) => !w.isClosedOrVerified).toList();
    final overdueWos = openWos.where((w) => w.isOverdue).length;
    final calIssues = calibrations
        .where((c) => c.status != CalibrationStatus.valid)
        .length;
    final lowStockCount =
        spareParts.where((p) => p.isLowStock || p.isOutOfStock).length;

    final totalValueUsd = assets.fold<double>(0, (s, a) => s + a.purchaseCostUsd);
    final isNarrow = MediaQuery.sizeOf(context).width < 880;

    final categorySegments = <ChartSegment>[
      ChartSegment(
        label: 'Medical Device',
        value: assets.where((a) => a.category == 'Medical Device').length,
        color: const Color(0xFF0E6B68),
      ),
      ChartSegment(
        label: 'Imaging',
        value: assets.where((a) => a.category == 'Imaging').length,
        color: const Color(0xFF1E6FA8),
      ),
      ChartSegment(
        label: 'Laboratory',
        value: assets.where((a) => a.category == 'Laboratory').length,
        color: const Color(0xFF6A4C93),
      ),
      ChartSegment(
        label: 'Facilities',
        value: assets.where((a) => a.category == 'Facilities').length,
        color: const Color(0xFFD9822B),
      ),
      ChartSegment(
        label: 'IT & Telemetry',
        value: assets.where((a) => a.category == 'IT & Telemetry').length,
        color: const Color(0xFF455A64),
      ),
    ];

    final statusSegments = [
      ChartSegment(
        label: 'In Service',
        value: inServiceCount,
        color: const Color(0xFF1F8A5B),
      ),
      ChartSegment(
        label: 'PM Due',
        value: assets.where((a) => a.status == AssetStatus.pmDue).length,
        color: const Color(0xFFD9822B),
      ),
      ChartSegment(
        label: 'Under Repair',
        value: underRepairCount,
        color: const Color(0xFFC62828),
      ),
      ChartSegment(
        label: 'Quarantined',
        value: quarantinedCount,
        color: const Color(0xFF7B1FA2),
      ),
    ];

    return ListView(
      padding: EdgeInsets.all(isNarrow ? 14 : 24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Clinical Engineering & Asset Command',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Scope: $facility • Fleet Capital Value \$${(totalValueUsd / 1000).toStringAsFixed(0)}k • Simulated Live Telemetry',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // KPI Row
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            KpiMetricCard(
              label: 'Managed Assets',
              value: '${assets.length}',
              subtitle: '$criticalAssets Critical Risk • $quarantinedCount Quarantined',
              icon: Icons.inventory_2_rounded,
              color: const Color(0xFF0E6B68),
              onTap: () => ref.read(currentSectionProvider.notifier).state =
                  AppSection.assets,
            ),
            KpiMetricCard(
              label: 'Open Work Orders',
              value: '${openWos.length}',
              subtitle: '$overdueWos SLA overdue • ${workOrders.length} total',
              icon: Icons.build_circle_rounded,
              color: overdueWos > 0
                  ? const Color(0xFFC62828)
                  : const Color(0xFF1E6FA8),
              onTap: () => ref.read(currentSectionProvider.notifier).state =
                  AppSection.workOrders,
            ),
            KpiMetricCard(
              label: 'PM & Calibration Alerts',
              value: '${pmDueAssets + calIssues}',
              subtitle: '$pmDueAssets PM due/overdue • $calIssues Cal alerts',
              icon: Icons.tune_rounded,
              color: const Color(0xFFD9822B),
              onTap: () => ref.read(currentSectionProvider.notifier).state =
                  AppSection.calibration,
            ),
            KpiMetricCard(
              label: 'Low-Stock Critical Parts',
              value: '$lowStockCount',
              subtitle: '${spareParts.length} SKUs tracked in Biomed store',
              icon: Icons.precision_manufacturing_rounded,
              color: const Color(0xFF6A4C93),
              onTap: () => ref.read(currentSectionProvider.notifier).state =
                  AppSection.inventory,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Guided Scenarios Strip
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Interactive Real-World Demo Scenarios',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Click any scenario to auto-configure role permissions, dataset scale, and navigate straight into the workflow.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final s in DemoScenario.values)
                      SizedBox(
                        width: 240,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () =>
                              ScenarioController.launchScenario(ref, s),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                s.subtitle,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Charts Row
        Flex(
          direction: isNarrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: isNarrow ? 0 : 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fleet Readiness Health',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      DonutSummaryChart(
                        centerValue:
                            '${assets.isEmpty ? 0 : ((inServiceCount / assets.length) * 100).round()}%',
                        centerLabel: 'In Service',
                        segments: statusSegments,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: isNarrow ? 0 : 14, height: isNarrow ? 14 : 0),
            Expanded(
              flex: isNarrow ? 0 : 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assets by Clinical Category',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      HorizontalBarList(items: categorySegments),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Critical Attention & Audit Feed
        Flex(
          direction: isNarrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: isNarrow ? 0 : 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Critical Risk & Downtime Spotlight',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      for (final a in assets
                          .where((a) =>
                              a.status == AssetStatus.underRepair ||
                              a.status == AssetStatus.quarantined ||
                              a.isPmOverdue)
                          .take(5))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor:
                                assetStatusColor(a.status).withValues(alpha: 0.14),
                            child: Icon(
                              Icons.warning_amber_rounded,
                              color: assetStatusColor(a.status),
                            ),
                          ),
                          title: Text('${a.assetTag} • ${a.name}'),
                          subtitle: Text(
                            '${a.department} • Next PM: ${formatShortDate(a.nextMaintenanceDate)}',
                          ),
                          trailing: StatusPill(
                            label: a.status.label,
                            color: assetStatusColor(a.status),
                          ),
                          onTap: () => showAssetDetailDialog(context, a),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: isNarrow ? 0 : 14, height: isNarrow ? 14 : 0),
            Expanded(
              flex: isNarrow ? 0 : 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Urgent Work Orders & Audit Activity',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      for (final wo in openWos.take(3))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.build_circle_outlined,
                            color: workOrderPriorityColor(wo.priority),
                          ),
                          title: Text('${wo.id} • ${wo.assetTag}'),
                          subtitle: Text('${wo.assignedTo} • ${wo.status.label}'),
                          trailing: wo.isOverdue
                              ? const StatusPill(
                                  label: 'OVERDUE',
                                  color: Color(0xFFC62828),
                                )
                              : StatusPill(
                                  label: wo.priority.label,
                                  color: workOrderPriorityColor(wo.priority),
                                ),
                          onTap: () => showWorkOrderDetailDialog(context, wo.id),
                        ),
                      const Divider(),
                      for (final ev in auditEvents.take(3))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.verified_user_outlined, size: 18),
                          title: Text('${ev.action} (${ev.entityId})'),
                          subtitle: Text('${ev.actor} • ${ev.details}'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
