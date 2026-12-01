import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/scenario_controller.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/demo_dialogs.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../providers/stress_test_provider.dart';

class StressTestPage extends ConsumerWidget {
  const StressTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checks = ref.watch(stressTestProvider);
    final notifier = ref.read(stressTestProvider.notifier);
    final assetsState = ref.watch(assetsProvider);
    final netMode = ref.watch(networkModeProvider);
    final role = ref.watch(currentRoleProvider);
    final auditEvents = ref.watch(auditLogProvider);
    final offlineQueue = ref.watch(offlineQueueProvider);

    final width = MediaQuery.sizeOf(context).width;
    final breakpointLabel = width >= 1080
        ? 'Desktop (>=1080px)'
        : width >= 760
            ? 'Tablet (760–1079px)'
            : 'Mobile (<760px)';

    final passedCount =
        checks.where((c) => c.status == StressCheckStatus.passed).length;

    return ListView(
      padding: const EdgeInsets.all(20),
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
                  'Prototype Stress Test & Verification Lab',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Live Viewport: ${width.round()}px ($breakpointLabel) • $passedCount / ${checks.length} Checks Verified',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset All Demo Data'),
              onPressed: () => ScenarioController.resetAllDemoData(ref),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Quick Simulator Controls
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Environment & Fault Simulators',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      label: Text(
                        assetsState.syntheticScaleLoaded
                            ? 'Unload 1,500 Synthetic Assets'
                            : 'Generate 1,500 Synthetic Assets',
                      ),
                      onPressed: () => ref
                          .read(assetsProvider.notifier)
                          .toggleSyntheticDataset(!assetsState.syntheticScaleLoaded),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.wifi_tethering_error_rounded, size: 18),
                      label: Text('Network: ${netMode.label}'),
                      onPressed: () => showNetworkSimulationDialog(context, ref),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.badge_outlined, size: 18),
                      label: Text('Persona: ${role.label}'),
                      onPressed: () => showRolePermissionsDialog(context, ref),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.cloud_queue_rounded, size: 18),
                      label: Text('Offline Queue (${offlineQueue.length})'),
                      onPressed: () => showScenarioLauncherDialog(context, ref),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Interactive TEST_PLAN checklist
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Interactive Verification Checklist (TEST_PLAN.md)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final c in checks)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      c.status == StressCheckStatus.passed
                          ? Icons.check_circle
                          : c.status == StressCheckStatus.failed
                              ? Icons.cancel
                              : Icons.radio_button_unchecked,
                      color: c.status == StressCheckStatus.passed
                          ? Colors.green
                          : c.status == StressCheckStatus.failed
                              ? Colors.red
                              : null,
                    ),
                    title: Text('${c.section} — ${c.title}'),
                    subtitle: Text(c.guidance),
                    trailing: SegmentedButton<StressCheckStatus>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: StressCheckStatus.pending, label: Text('Todo')),
                        ButtonSegment(value: StressCheckStatus.passed, label: Text('Pass')),
                        ButtonSegment(value: StressCheckStatus.failed, label: Text('Fail')),
                      ],
                      selected: {c.status},
                      onSelectionChanged: (s) => notifier.setStatus(c.id, s.first),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Immutable Audit Trail Viewer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Global Immutable Audit Log (${auditEvents.length} events)',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final ev in auditEvents.take(12))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.receipt_long_outlined, size: 18),
                    title: Text('${ev.action} • ${ev.entityType} (${ev.entityId})'),
                    subtitle: Text('${formatDateTime(ev.timestamp)} • ${ev.actor} (${ev.roleLabel}) — ${ev.details}'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
