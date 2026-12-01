import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/domain/asset_entity.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../domain/work_order_entity.dart';
import '../../domain/work_order_rules.dart';
import '../providers/work_orders_provider.dart';

void showCreateWorkOrderDialog(BuildContext context, {Asset? preselectedAsset}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => _CreateWorkOrderDialog(preselectedAsset: preselectedAsset),
  );
}

void showWorkOrderDetailDialog(BuildContext context, String workOrderId) {
  showDialog<void>(
    context: context,
    builder: (ctx) => _WorkOrderDetailDialog(workOrderId: workOrderId),
  );
}

class _CreateWorkOrderDialog extends ConsumerStatefulWidget {
  final Asset? preselectedAsset;
  const _CreateWorkOrderDialog({this.preselectedAsset});

  @override
  ConsumerState<_CreateWorkOrderDialog> createState() =>
      _CreateWorkOrderDialogState();
}

class _CreateWorkOrderDialogState extends ConsumerState<_CreateWorkOrderDialog> {
  String? _selectedAssetId;
  WorkOrderType _type = WorkOrderType.corrective;
  WorkOrderPriority _priority = WorkOrderPriority.high;
  String _assignee = 'Unassigned';
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedAssetId = widget.preselectedAsset?.id;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assets = ref.watch(assetsProvider).allAssets.take(40).toList();
    final effectiveId = _selectedAssetId ?? assets.first.id;

    return AlertDialog(
      title: const Text('Create Maintenance Work Order'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: effectiveId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Equipment / Asset'),
                items: assets
                    .map(
                      (a) => DropdownMenuItem(
                        value: a.id,
                        child: Text('${a.assetTag} • ${a.name} (${a.department})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedAssetId = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<WorkOrderType>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Work Order Type'),
                      items: WorkOrderType.values
                          .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                          .toList(),
                      onChanged: (v) => setState(() => _type = v ?? _type),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<WorkOrderPriority>(
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: WorkOrderPriority.values
                          .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                          .toList(),
                      onChanged: (v) => setState(() => _priority = v ?? _priority),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _assignee,
                decoration: const InputDecoration(labelText: 'Assign Technician'),
                items: DemoSeed.technicians
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _assignee = v ?? 'Unassigned'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Problem Description / Scope *',
                  hintText: 'Describe fault symptoms, alarm codes, or PM scope...',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_descCtrl.text.trim().length < 5) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter a problem description (min 5 chars).'),
                ),
              );
              return;
            }
            final asset = assets.firstWhere((a) => a.id == effectiveId);
            final woId = ref.read(workOrdersProvider.notifier).createWorkOrder(
                  asset: asset,
                  type: _type,
                  priority: _priority,
                  description: _descCtrl.text.trim(),
                  assignedTo: _assignee,
                );
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Created $woId for ${asset.assetTag}.')),
            );
          },
          child: const Text('Create Work Order'),
        ),
      ],
    );
  }
}

class _WorkOrderDetailDialog extends ConsumerStatefulWidget {
  final String workOrderId;
  const _WorkOrderDetailDialog({required this.workOrderId});

  @override
  ConsumerState<_WorkOrderDetailDialog> createState() =>
      _WorkOrderDetailDialogState();
}

class _WorkOrderDetailDialogState extends ConsumerState<_WorkOrderDetailDialog> {
  late TextEditingController _resolutionCtrl;
  String? _selectedAssignee;
  String? _transitionError;

  @override
  void initState() {
    super.initState();
    final wo = ref
        .read(workOrdersProvider)
        .where((w) => w.id == widget.workOrderId)
        .firstOrNull;
    _resolutionCtrl = TextEditingController(text: wo?.resolution ?? '');
    _selectedAssignee = wo?.assignedTo ?? 'Unassigned';
  }

  @override
  void dispose() {
    _resolutionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(workOrdersProvider);
    final wo = orders.where((w) => w.id == widget.workOrderId).firstOrNull;
    if (wo == null) {
      return const AlertDialog(title: Text('Work order not found'));
    }

    final role = ref.watch(currentRoleProvider);
    final legalNext = WorkOrderRules.legalNextStatuses(wo.status);

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          wo.id,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        StatusPill(
                          label: wo.status.label,
                          color: workOrderStatusColor(wo.status),
                        ),
                        StatusPill(
                          label: wo.priority.label,
                          color: workOrderPriorityColor(wo.priority),
                        ),
                        if (wo.isOverdue)
                          const StatusPill(
                            label: 'SLA OVERDUE',
                            color: Color(0xFFC62828),
                            icon: Icons.schedule,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                '${wo.assetTag} • ${wo.assetName} (${wo.department}, ${wo.facility})',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Divider(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      'Scope / Fault Description',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(wo.description),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: DemoSeed.technicians.contains(_selectedAssignee)
                                ? _selectedAssignee
                                : DemoSeed.technicians.first,
                            decoration: const InputDecoration(labelText: 'Assigned Engineer / Tech'),
                            items: DemoSeed.technicians
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: wo.status == WorkOrderStatus.closed
                                ? null
                                : (v) => setState(() => _selectedAssignee = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Reported / Due SLA'),
                            child: Text(
                              '${formatShortDate(wo.reportedAt)} → ${formatDateTime(wo.dueAt)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _resolutionCtrl,
                      maxLines: 3,
                      readOnly: wo.status == WorkOrderStatus.closed,
                      decoration: const InputDecoration(
                        labelText: 'Technical Resolution & Verification Notes',
                        hintText: 'Required (min 8 chars) before marking Completed...',
                      ),
                    ),
                    if (wo.consumedParts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Consumed Spare Parts',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: wo.consumedParts
                            .map((p) => Chip(label: Text(p)))
                            .toList(),
                      ),
                    ],
                    if (_transitionError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          _transitionError!,
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      'Workflow Transitions (Current Role: ${role.label})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final target in WorkOrderStatus.values)
                          if (target != wo.status)
                            Builder(
                              builder: (context) {
                                final isLegal = legalNext.contains(target);
                                return OutlinedButton.icon(
                                  icon: Icon(
                                    isLegal ? Icons.arrow_forward : Icons.block,
                                    size: 16,
                                  ),
                                  label: Text('Move to ${target.label}'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isLegal ? null : Colors.grey,
                                  ),
                                  onPressed: () {
                                    final err = ref
                                        .read(workOrdersProvider.notifier)
                                        .transitionStatus(
                                          workOrderId: wo.id,
                                          target: target,
                                          assignee: _selectedAssignee,
                                          resolutionNote: _resolutionCtrl.text,
                                        );
                                    setState(() => _transitionError = err);
                                  },
                                );
                              },
                            ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const Text(
                      'Immutable Work Order Audit Trail',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    for (final e in wo.auditEvents.reversed)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.history, size: 18),
                        title: Text('${e.action} • ${e.actor}'),
                        subtitle: Text('${formatDateTime(e.timestamp)} — ${e.note}'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
