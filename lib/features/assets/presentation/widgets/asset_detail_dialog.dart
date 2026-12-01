import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../documents/presentation/providers/documents_provider.dart';
import '../../../work_orders/presentation/providers/work_orders_provider.dart';
import '../../../work_orders/presentation/widgets/work_order_dialogs.dart';
import '../../domain/asset_entity.dart';
import '../providers/assets_provider.dart';

void showAssetDetailDialog(BuildContext context, Asset asset) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AssetDetailDialog(assetId: asset.id),
  );
}

class AssetDetailDialog extends ConsumerStatefulWidget {
  final String assetId;
  const AssetDetailDialog({super.key, required this.assetId});

  @override
  ConsumerState<AssetDetailDialog> createState() => _AssetDetailDialogState();
}

class _AssetDetailDialogState extends ConsumerState<AssetDetailDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assets = ref.watch(assetsProvider).allAssets;
    final asset = assets.where((a) => a.id == widget.assetId).firstOrNull;
    if (asset == null) {
      return AlertDialog(
        title: const Text('Asset not found'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      );
    }

    final role = ref.watch(currentRoleProvider);
    final workOrders = ref
        .watch(workOrdersProvider)
        .where((w) => w.assetId == asset.id)
        .toList();
    final docs = ref
        .watch(documentsProvider)
        .where((d) => d.assetId == asset.id)
        .toList();

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 680),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              asset.assetTag,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            StatusPill(
                              label: asset.status.label,
                              color: assetStatusColor(asset.status),
                            ),
                            StatusPill(
                              label: '${asset.riskClass.label} Risk',
                              color: riskColor(asset.riskClass),
                            ),
                            StatusPill(
                              label: asset.criticality.label,
                              color: Colors.blueGrey,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          asset.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${asset.manufacturer} • ${asset.model} • S/N ${asset.serialNumber}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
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
            ),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: [
                const Tab(text: 'Summary & Specs'),
                Tab(text: 'Lifecycle (${asset.lifecycleEvents.length})'),
                Tab(text: 'Work Orders (${workOrders.length})'),
                Tab(text: 'Evidence (${docs.length})'),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _SummaryTab(asset: asset, role: role),
                  _LifecycleTab(asset: asset, role: role),
                  _WorkOrdersTab(asset: asset, workOrders: workOrders, role: role),
                  _DocumentsTab(docs: docs, role: role),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTab extends ConsumerWidget {
  final Asset asset;
  final UserRole role;
  const _SummaryTab({required this.asset, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canEdit = RolePermissions.canCreateOrEditAsset(role);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            _SpecField('Facility', asset.facility),
            _SpecField('Location', asset.fullLocation),
            _SpecField('Department', asset.department),
            _SpecField('Custodian', asset.custodian),
            _SpecField('Category', asset.category),
            _SpecField('Acquisition Cost', '\$${asset.purchaseCostUsd.toStringAsFixed(0)}'),
            _SpecField('Commissioned', formatShortDate(asset.commissioningDate)),
            _SpecField(
              'Warranty End',
              '${formatShortDate(asset.warrantyEnd)} (${asset.isWarrantyActive ? "Active" : "Expired"})',
            ),
            _SpecField('Service Contract', formatShortDate(asset.serviceContractEnd)),
            _SpecField('Last Maintenance', formatShortDate(asset.lastMaintenanceDate)),
            _SpecField(
              'Next PM Due',
              '${formatShortDate(asset.nextMaintenanceDate)}${asset.isPmOverdue ? " (OVERDUE)" : ""}',
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Operational Status Control',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            if (!canEdit)
              Text(
                'Read-only for ${role.shortName}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in AssetStatus.values)
              ChoiceChip(
                label: Text(s.label),
                selected: asset.status == s,
                onSelected: canEdit
                    ? (selected) {
                        if (selected) {
                          ref
                              .read(assetsProvider.notifier)
                              .updateAssetStatus(asset.id, s);
                        }
                      }
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _SpecField extends StatelessWidget {
  final String label;
  final String value;
  const _SpecField(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        ],
      ),
    );
  }
}

class _LifecycleTab extends ConsumerWidget {
  final Asset asset;
  final UserRole role;
  const _LifecycleTab({required this.asset, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canLog = RolePermissions.canRetireOrTransferAsset(role);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Asset Lifecycle Timeline',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Log Event'),
              onPressed: canLog ? () => _showAddEventDialog(context, ref) : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final event in asset.lifecycleEvents)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(
                  event.stage.contains('PM') || event.stage.contains('Maintenance')
                      ? Icons.build
                      : event.stage.contains('Incident') ||
                              event.stage.contains('Failure') ||
                              event.stage.contains('Recall')
                          ? Icons.warning_amber
                          : Icons.timeline,
                  size: 18,
                ),
              ),
              title: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${event.stage} • ${formatShortDate(event.date)} • ${event.actor}\n${event.notes}',
              ),
              isThreeLine: true,
            ),
          ),
      ],
    );
  }

  void _showAddEventDialog(BuildContext context, WidgetRef ref) {
    String stage = 'Department Transfer';
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Lifecycle Event'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: stage,
                decoration: const InputDecoration(labelText: 'Lifecycle Stage'),
                items: const [
                  'Department Transfer',
                  'Preventive Maintenance',
                  'Calibration',
                  'Safety Recall',
                  'Decommissioned',
                ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => stage = v ?? stage,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Event Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes / Evidence Reference'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              ref.read(assetsProvider.notifier).logLifecycleEvent(
                    asset.id,
                    LifecycleEvent(
                      id: 'le-${DateTime.now().millisecondsSinceEpoch}',
                      date: DateTime.now(),
                      stage: stage,
                      title: titleCtrl.text.trim(),
                      actor: role.actorName,
                      notes: notesCtrl.text.trim().isEmpty
                          ? 'Recorded in asset lifecycle log.'
                          : notesCtrl.text.trim(),
                    ),
                    nextStatus: stage == 'Decommissioned'
                        ? AssetStatus.decommissioned
                        : null,
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Save Event'),
          ),
        ],
      ),
    );
  }
}

class _WorkOrdersTab extends StatelessWidget {
  final Asset asset;
  final List workOrders;
  final UserRole role;
  const _WorkOrdersTab({
    required this.asset,
    required this.workOrders,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Maintenance & Repair History',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            if (RolePermissions.canCreateWorkOrder(role))
              FilledButton.tonalIcon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Work Order'),
                onPressed: () => showCreateWorkOrderDialog(context, preselectedAsset: asset),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (workOrders.isEmpty)
          const Text('No work orders recorded for this asset yet.'),
        for (final wo in workOrders)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${wo.id} • ${wo.type.label} (${wo.priority.label})'),
              subtitle: Text('${wo.description}\nAssigned: ${wo.assignedTo}'),
              isThreeLine: true,
              trailing: StatusPill(
                label: wo.status.label,
                color: workOrderStatusColor(wo.status),
              ),
              onTap: () => showWorkOrderDetailDialog(context, wo.id),
            ),
          ),
      ],
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  final List docs;
  final UserRole role;
  const _DocumentsTab({required this.docs, required this.role});

  @override
  Widget build(BuildContext context) {
    final canViewRestricted = RolePermissions.canViewRestrictedDocuments(role);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (docs.isEmpty) const Text('No evidence documents linked to this asset.'),
        for (final d in docs)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(d.title),
              subtitle: Text(
                '${d.fileName} (${d.fileSizeLabel}) • Policy: ${d.accessPolicy.label}',
              ),
              trailing: d.accessPolicy.name == 'restrictedAudit' && !canViewRestricted
                  ? const StatusPill(label: 'Access Restricted', color: Colors.red)
                  : StatusPill(
                      label: d.expiryState.label,
                      color: docExpiryColor(d.expiryState),
                    ),
            ),
          ),
      ],
    );
  }
}
