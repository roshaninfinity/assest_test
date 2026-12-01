import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../domain/asset_entity.dart';
import '../providers/assets_provider.dart';

void showAddAssetDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => const AddAssetDialog(),
  );
}

class AddAssetDialog extends ConsumerStatefulWidget {
  const AddAssetDialog({super.key});

  @override
  ConsumerState<AddAssetDialog> createState() => _AddAssetDialogState();
}

class _AddAssetDialogState extends ConsumerState<AddAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _tagCtrl = TextEditingController(text: 'MED-${DateTime.now().minute}99');
  final _nameCtrl = TextEditingController();
  final _mfgCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _deptCtrl = TextEditingController(text: 'ICU');
  final _locCtrl = TextEditingController(text: 'Tower A • 3F • Bay 09');
  final _custodianCtrl = TextEditingController(text: 'R. Kapoor, RN');
  final _costCtrl = TextEditingController(text: '12500');

  String _category = 'Medical Device';
  String _facility = 'Metro General Hospital';
  RiskClass _risk = RiskClass.high;
  AssetCriticality _criticality = AssetCriticality.lifeSupport;

  @override
  void dispose() {
    _tagCtrl.dispose();
    _nameCtrl.dispose();
    _mfgCtrl.dispose();
    _modelCtrl.dispose();
    _serialCtrl.dispose();
    _deptCtrl.dispose();
    _locCtrl.dispose();
    _custodianCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Commission New Hospital Asset'),
      content: SizedBox(
        width: 540,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _tagCtrl,
                        decoration: const InputDecoration(labelText: 'Asset Tag *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Equipment Name *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: DemoSeed.categories
                            .where((c) => c != 'All')
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _category = v ?? _category),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _facility,
                        decoration: const InputDecoration(labelText: 'Facility'),
                        items: DemoSeed.facilities
                            .where((f) => f != 'All Facilities')
                            .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                            .toList(),
                        onChanged: (v) => setState(() => _facility = v ?? _facility),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _mfgCtrl,
                        decoration: const InputDecoration(labelText: 'Manufacturer'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _modelCtrl,
                        decoration: const InputDecoration(labelText: 'Model'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _serialCtrl,
                        decoration: const InputDecoration(labelText: 'Serial Number *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _deptCtrl,
                        decoration: const InputDecoration(labelText: 'Department'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _locCtrl,
                        decoration: const InputDecoration(labelText: 'Room / Bay'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<RiskClass>(
                        initialValue: _risk,
                        decoration: const InputDecoration(labelText: 'Risk Class'),
                        items: RiskClass.values
                            .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                            .toList(),
                        onChanged: (v) => setState(() => _risk = v ?? _risk),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<AssetCriticality>(
                        initialValue: _criticality,
                        decoration: const InputDecoration(labelText: 'Criticality'),
                        items: AssetCriticality.values
                            .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _criticality = v ?? _criticality),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _costCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Cost (USD)'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final now = DateTime.now();
            final role = ref.read(currentRoleProvider);
            final asset = Asset(
              id: 'ast-${now.millisecondsSinceEpoch}',
              assetTag: _tagCtrl.text.trim(),
              name: _nameCtrl.text.trim(),
              category: _category,
              manufacturer:
                  _mfgCtrl.text.trim().isEmpty ? 'OEM Medical' : _mfgCtrl.text.trim(),
              model: _modelCtrl.text.trim().isEmpty ? 'Standard' : _modelCtrl.text.trim(),
              serialNumber: _serialCtrl.text.trim(),
              facility: _facility,
              building: 'Tower A',
              floor: '2F',
              department: _deptCtrl.text.trim(),
              location: _locCtrl.text.trim(),
              custodian: _custodianCtrl.text.trim(),
              status: AssetStatus.inService,
              riskClass: _risk,
              criticality: _criticality,
              acquisitionDate: now,
              commissioningDate: now,
              warrantyEnd: now.add(const Duration(days: 730)),
              serviceContractEnd: now.add(const Duration(days: 1095)),
              lastMaintenanceDate: now,
              nextMaintenanceDate: now.add(const Duration(days: 180)),
              purchaseCostUsd: double.tryParse(_costCtrl.text.trim()) ?? 0,
              lifecycleEvents: [
                LifecycleEvent(
                  id: 'le-${now.millisecondsSinceEpoch}',
                  date: now,
                  stage: 'Commissioning',
                  title: 'Incoming Acceptance & Electrical Safety Passed',
                  actor: role.actorName,
                  notes: 'Commissioned directly via Asset Register.',
                ),
              ],
            );
            await ref.read(assetsProvider.notifier).addAsset(asset);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Commission Asset'),
        ),
      ],
    );
  }
}
