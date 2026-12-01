import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../offline/offline_queue.dart';
import '../permissions/role_permissions.dart';
import '../state/scenario_controller.dart';
import '../state/session_provider.dart';

void showScenarioLauncherDialog(BuildContext context, WidgetRef ref) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.play_circle_outline_rounded),
          SizedBox(width: 8),
          Text('Guided Hospital Demo Scenarios'),
        ],
      ),
      content: SizedBox(
        width: 580,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jump directly into realistic clinical engineering & compliance scenarios with pre-configured role, data, and navigation.',
              ),
              const SizedBox(height: 12),
              for (final scenario in DemoScenario.values)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${DemoScenario.values.indexOf(scenario) + 1}'),
                    ),
                    title: Text(
                      scenario.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${scenario.subtitle}\nRole: ${scenario.recommendedRole.label}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScenarioController.launchScenario(ref, scenario);
                      },
                      child: const Text('Launch'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ScenarioController.resetAllDemoData(ref);
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Demo dataset & state reset to defaults.')),
            );
          },
          child: const Text('Reset All Demo Data'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void showRolePermissionsDialog(BuildContext context, WidgetRef ref) {
  final current = ref.read(currentRoleProvider);
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Switch Demo Persona / Role'),
      content: SizedBox(
        width: 520,
        child: RadioGroup<UserRole>(
          groupValue: current,
          onChanged: (selected) {
            if (selected != null) {
              ref.read(currentRoleProvider.notifier).state = selected;
              Navigator.pop(ctx);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final role in UserRole.values)
                RadioListTile<UserRole>(
                  value: role,
                  title: Text('${role.label} (${role.actorName})'),
                  subtitle: Text(role.description),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}

void showNetworkSimulationDialog(BuildContext context, WidgetRef ref) {
  final current = ref.read(networkModeProvider);
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Network & Offline Simulator'),
      content: SizedBox(
        width: 480,
        child: RadioGroup<NetworkSimulationMode>(
          groupValue: current,
          onChanged: (selected) {
            if (selected != null) {
              ref.read(networkModeProvider.notifier).state = selected;
              Navigator.pop(ctx);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final mode in NetworkSimulationMode.values)
                RadioListTile<NetworkSimulationMode>(
                  value: mode,
                  title: Text(mode.label),
                  subtitle: Text(mode.description),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}

void showExportPreviewDialog(
  BuildContext context, {
  required String title,
  required String content,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 640,
        height: 360,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
      ),
      actions: [
        OutlinedButton.icon(
          icon: const Icon(Icons.copy_rounded),
          label: const Text('Copy to Clipboard'),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: content));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Export snapshot copied to clipboard.')),
            );
          },
        ),
        FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
      ],
    ),
  );
}
