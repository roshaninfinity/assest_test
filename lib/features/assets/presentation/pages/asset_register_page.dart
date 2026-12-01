import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/offline/offline_queue.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/demo_dialogs.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../domain/asset_entity.dart';
import '../providers/assets_provider.dart';
import '../widgets/add_asset_dialog.dart';
import '../widgets/asset_detail_dialog.dart';

class AssetRegisterPage extends ConsumerStatefulWidget {
  const AssetRegisterPage({super.key});

  @override
  ConsumerState<AssetRegisterPage> createState() => _AssetRegisterPageState();
}

class _AssetRegisterPageState extends ConsumerState<AssetRegisterPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assetsProvider);
    final notifier = ref.read(assetsProvider.notifier);
    final filtered = ref.watch(filteredAssetsProvider);
    final role = ref.watch(currentRoleProvider);
    final canBulk = RolePermissions.canBulkUpdateAssets(role);
    final canCreate = RolePermissions.canCreateOrEditAsset(role);

    final departments = <String>{
      'All',
      ...state.allAssets.map((a) => a.department),
    }.toList()
      ..sort();

    final totalPages = math.max(1, (filtered.length / state.pageSize).ceil());
    final safePage = state.pageIndex.clamp(0, totalPages - 1);
    final startIdx = safePage * state.pageSize;
    final endIdx = math.min(startIdx + state.pageSize, filtered.length);
    final pageItems =
        filtered.isEmpty ? <Asset>[] : filtered.sublist(startIdx, endIdx);

    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    return Padding(
      padding: EdgeInsets.all(compact ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hospital Asset Register',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${filtered.length} matching records (${state.allAssets.length} loaded in memory)',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    avatar: Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: state.syntheticScaleLoaded
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    label: Text(
                      state.syntheticScaleLoaded
                          ? '1,500+ Fleet Active'
                          : 'Load 1,500+ Fleet',
                    ),
                    selected: state.syntheticScaleLoaded,
                    onSelected: notifier.toggleSyntheticDataset,
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Sync / Refresh'),
                    onPressed: notifier.refreshFromRepository,
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Export CSV'),
                    onPressed: () {
                      final buffer = StringBuffer(
                        'AssetTag,Name,Category,Facility,Department,Risk,Status,NextPM\n',
                      );
                      for (final a in filtered.take(100)) {
                        buffer.writeln(
                          '${a.assetTag},"${a.name}",${a.category},"${a.facility}",${a.department},${a.riskClass.label},${a.status.label},${formatShortDate(a.nextMaintenanceDate)}',
                        );
                      }
                      showExportPreviewDialog(
                        context,
                        title: 'Asset Register CSV Snapshot (First ${math.min(100, filtered.length)} rows)',
                        content: buffer.toString(),
                      );
                    },
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Commission Asset'),
                    onPressed: canCreate ? () => showAddAssetDialog(context) : null,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Multi-facet Filter Toolbar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: compact ? double.infinity : 270,
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: notifier.setQuery,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        labelText: 'Search tag, name, serial, OEM, room',
                        suffixIcon: state.query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  notifier.setQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 175,
                    child: DropdownButtonFormField<String>(
                      initialValue: state.categoryFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: DemoSeed.categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => notifier.setCategory(v ?? 'All'),
                    ),
                  ),
                  SizedBox(
                    width: 175,
                    child: DropdownButtonFormField<AssetStatus?>(
                      initialValue: state.statusFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        const DropdownMenuItem<AssetStatus?>(
                          value: null,
                          child: Text('All Statuses', overflow: TextOverflow.ellipsis),
                        ),
                        ...AssetStatus.values.map(
                          (s) => DropdownMenuItem<AssetStatus?>(
                            value: s,
                            child: Text(s.label, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: notifier.setStatusFilter,
                    ),
                  ),
                  SizedBox(
                    width: 155,
                    child: DropdownButtonFormField<RiskClass?>(
                      initialValue: state.riskFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Risk Class'),
                      items: [
                        const DropdownMenuItem<RiskClass?>(
                          value: null,
                          child: Text('All Risks', overflow: TextOverflow.ellipsis),
                        ),
                        ...RiskClass.values.map(
                          (r) => DropdownMenuItem<RiskClass?>(
                            value: r,
                            child: Text(r.label, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: notifier.setRiskFilter,
                    ),
                  ),
                  SizedBox(
                    width: 195,
                    child: DropdownButtonFormField<String>(
                      initialValue: departments.contains(state.departmentFilter)
                          ? state.departmentFilter
                          : 'All',
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Department'),
                      items: departments
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(d, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => notifier.setDepartmentFilter(v ?? 'All'),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: const Text('Clear'),
                    onPressed: () {
                      _searchCtrl.clear();
                      notifier.clearAllFilters();
                    },
                  ),
                ],
              ),
            ),
          ),

          if (state.selectedIds.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${state.selectedIds.length} selected',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    FilledButton.tonal(
                      onPressed: canBulk
                          ? () => notifier.bulkUpdateStatus(AssetStatus.inService)
                          : null,
                      child: const Text('Set In Service'),
                    ),
                    FilledButton.tonal(
                      onPressed: canBulk
                          ? () => notifier.bulkUpdateStatus(AssetStatus.pmDue)
                          : null,
                      child: const Text('Flag PM Due'),
                    ),
                    TextButton(
                      onPressed: notifier.clearSelection,
                      child: const Text('Clear Selection'),
                    ),
                    if (!canBulk)
                      Text(
                        'Bulk updates require Clinical Engineer role',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          Expanded(
            child: state.isLoading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Loading asset register (simulated API latency)...'),
                      ],
                    ),
                  )
                : state.errorMessage != null
                    ? EmptyStateCard(
                        icon: Icons.cloud_off_rounded,
                        title: 'Failed to Load Asset Register',
                        message: state.errorMessage!,
                        actionLabel: 'Retry Now',
                        onAction: () {
                          ref.read(networkModeProvider.notifier).state =
                              NetworkSimulationMode.online;
                          notifier.refreshFromRepository();
                        },
                      )
                    : filtered.isEmpty
                        ? EmptyStateCard(
                            icon: Icons.search_off_rounded,
                            title: 'No Matching Assets',
                            message:
                                'Adjust your search query or reset active category, status, and risk filters.',
                            actionLabel: 'Clear All Filters',
                            onAction: () {
                              _searchCtrl.clear();
                              notifier.clearAllFilters();
                            },
                          )
                        : compact
                            ? _MobileAssetList(
                                items: pageItems,
                                selectedIds: state.selectedIds,
                                onToggleSelect: notifier.toggleSelection,
                              )
                            : _DesktopAssetTable(
                                items: pageItems,
                                state: state,
                                notifier: notifier,
                              ),
          ),

          // Pagination Bar
          if (!state.isLoading && state.errorMessage == null && filtered.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(
                    'Showing ${startIdx + 1}–$endIdx of ${filtered.length}',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  const Text('Rows: ', style: TextStyle(fontSize: 12.5)),
                  DropdownButton<int>(
                    value: state.pageSize,
                    underline: const SizedBox.shrink(),
                    items: const [10, 15, 25, 50]
                        .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setPageSize(v);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: safePage > 0
                        ? () => notifier.setPageIndex(safePage - 1)
                        : null,
                  ),
                  Text('Page ${safePage + 1} / $totalPages'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: safePage < totalPages - 1
                        ? () => notifier.setPageIndex(safePage + 1)
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DesktopAssetTable extends StatelessWidget {
  final List<Asset> items;
  final AssetsState state;
  final AssetsNotifier notifier;

  const _DesktopAssetTable({
    required this.items,
    required this.state,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            showCheckboxColumn: true,
            sortColumnIndex: switch (state.sortField) {
              AssetSortField.tag => 0,
              AssetSortField.name => 1,
              AssetSortField.department => 3,
              AssetSortField.risk => 5,
              AssetSortField.nextPm => 6,
              AssetSortField.status => 7,
            },
            sortAscending: state.sortAscending,
            onSelectAll: (val) => notifier.selectPage(items, val ?? false),
            columns: [
              DataColumn(
                label: const Text('Tag'),
                onSort: (_, _) => notifier.setSort(AssetSortField.tag),
              ),
              DataColumn(
                label: const Text('Asset & Model'),
                onSort: (_, _) => notifier.setSort(AssetSortField.name),
              ),
              const DataColumn(label: Text('Category')),
              DataColumn(
                label: const Text('Department'),
                onSort: (_, _) => notifier.setSort(AssetSortField.department),
              ),
              const DataColumn(label: Text('Location')),
              DataColumn(
                label: const Text('Risk'),
                onSort: (_, _) => notifier.setSort(AssetSortField.risk),
              ),
              DataColumn(
                label: const Text('Next PM'),
                onSort: (_, _) => notifier.setSort(AssetSortField.nextPm),
              ),
              DataColumn(
                label: const Text('Status'),
                onSort: (_, _) => notifier.setSort(AssetSortField.status),
              ),
            ],
            rows: [
              for (final a in items)
                DataRow(
                  selected: state.selectedIds.contains(a.id),
                  onSelectChanged: (_) => notifier.toggleSelection(a.id),
                  cells: [
                    DataCell(
                      Text(
                        a.assetTag,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: () => showAssetDetailDialog(context, a),
                    ),
                    DataCell(
                      SizedBox(
                        width: 240,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${a.manufacturer} • ${a.serialNumber}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: () => showAssetDetailDialog(context, a),
                    ),
                    DataCell(Text(a.category)),
                    DataCell(Text(a.department)),
                    DataCell(Text(a.location)),
                    DataCell(
                      StatusPill(
                        label: a.riskClass.label,
                        color: riskColor(a.riskClass),
                      ),
                    ),
                    DataCell(
                      Text(
                        formatShortDate(a.nextMaintenanceDate),
                        style: TextStyle(
                          color: a.isPmOverdue
                              ? Colors.red
                              : a.isPmDueSoon
                                  ? Colors.orange.shade800
                                  : null,
                          fontWeight: a.isPmOverdue || a.isPmDueSoon
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    DataCell(
                      StatusPill(
                        label: a.status.label,
                        color: assetStatusColor(a.status),
                      ),
                      onTap: () => showAssetDetailDialog(context, a),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileAssetList extends StatelessWidget {
  final List<Asset> items;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggleSelect;

  const _MobileAssetList({
    required this.items,
    required this.selectedIds,
    required this.onToggleSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final a = items[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Checkbox(
              value: selectedIds.contains(a.id),
              onChanged: (_) => onToggleSelect(a.id),
            ),
            title: Text('${a.assetTag} • ${a.name}'),
            subtitle: Text(
              '${a.department} • ${a.fullLocation}\nPM: ${formatShortDate(a.nextMaintenanceDate)}',
            ),
            isThreeLine: true,
            trailing: StatusPill(
              label: a.status.label,
              color: assetStatusColor(a.status),
            ),
            onTap: () => showAssetDetailDialog(context, a),
          ),
        );
      },
    );
  }
}
