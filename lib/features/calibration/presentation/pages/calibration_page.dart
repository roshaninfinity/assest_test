import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../domain/calibration_entity.dart';
import '../providers/calibration_provider.dart';

class CalibrationPage extends ConsumerStatefulWidget {
  const CalibrationPage({super.key});

  @override
  ConsumerState<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends ConsumerState<CalibrationPage> {
  CalibrationStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(calibrationProvider);
    final facility = ref.watch(currentFacilityProvider);
    final role = ref.watch(currentRoleProvider);
    final canLog = RolePermissions.canLogCalibration(role);

    final filtered = records.where((c) {
      if (facility != 'All Facilities' && c.facility != facility) return false;
      if (_statusFilter != null && c.status != _statusFilter) return false;
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Metrology Calibration & PM Compliance',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'NIST-traceable calibration certificates, tolerance tracking & next PM due intervals',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ],
              ),
              FilledButton.icon(
                icon: const Icon(Icons.add_task_rounded, size: 18),
                label: const Text('Log Calibration'),
                onPressed: canLog ? () => _showLogCalibrationDialog(context) : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              for (final st in CalibrationStatus.values)
                FilterChip(
                  label: Text(st.label),
                  selected: _statusFilter == st,
                  onSelected: (_) => setState(
                    () => _statusFilter = _statusFilter == st ? null : st,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final c = filtered[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          calibrationStatusColor(c.status).withValues(alpha: 0.14),
                      child: Icon(
                        Icons.tune_rounded,
                        color: calibrationStatusColor(c.status),
                      ),
                    ),
                    title: Text(
                      '${c.assetTag} • ${c.assetName} (${c.certificateNumber})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${c.parameterMeasured} • Ref: ${c.referenceStandard}\n'
                      'Measured: ${c.measuredValue} (Spec: ${c.expectedRange}) • Next Due: ${formatShortDate(c.nextDueAt)}',
                    ),
                    isThreeLine: true,
                    trailing: StatusPill(
                      label: c.status.label,
                      color: calibrationStatusColor(c.status),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showLogCalibrationDialog(BuildContext context) {
    final assets = ref.read(assetsProvider).allAssets.take(25).toList();
    String selectedAssetId = assets.first.id;
    final paramCtrl = TextEditingController(text: 'Tidal Volume Accuracy @ 500 mL');
    final refCtrl = TextEditingController(text: 'TSI Certifier FA Plus');
    final rangeCtrl = TextEditingController(text: '475 - 525 mL');
    final measuredCtrl = TextEditingController(text: '498 mL');
    bool withinTolerance = true;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Record Calibration Certificate'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedAssetId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Asset'),
                    items: assets
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.id,
                            child: Text('${a.assetTag} • ${a.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setModalState(() => selectedAssetId = v ?? selectedAssetId),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: paramCtrl,
                    decoration: const InputDecoration(labelText: 'Parameter Measured'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: refCtrl,
                    decoration: const InputDecoration(labelText: 'Reference Standard'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: rangeCtrl,
                          decoration: const InputDecoration(labelText: 'Expected Spec'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: measuredCtrl,
                          decoration: const InputDecoration(labelText: 'Measured Reading'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Within Tolerance (Pass Certificate)'),
                    subtitle: const Text('If off, asset is automatically Quarantined'),
                    value: withinTolerance,
                    onChanged: (v) => setModalState(() => withinTolerance = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final asset = assets.firstWhere((a) => a.id == selectedAssetId);
                ref.read(calibrationProvider.notifier).logCalibration(
                      asset: asset,
                      parameter: paramCtrl.text.trim(),
                      referenceStandard: refCtrl.text.trim(),
                      expectedRange: rangeCtrl.text.trim(),
                      measuredValue: measuredCtrl.text.trim(),
                      withinTolerance: withinTolerance,
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save Certificate'),
            ),
          ],
        ),
      ),
    );
  }
}
