import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/data/synthetic_asset_generator.dart';
import '../../../../core/offline/offline_queue.dart';
import '../../../../core/state/session_provider.dart';
import '../../data/in_memory_asset_repository.dart';
import '../../domain/asset_entity.dart';

enum AssetSortField { tag, name, department, risk, nextPm, status }

class AssetsState {
  final List<Asset> allAssets;
  final String query;
  final String categoryFilter;
  final AssetStatus? statusFilter;
  final RiskClass? riskFilter;
  final String departmentFilter;
  final AssetSortField sortField;
  final bool sortAscending;
  final int pageIndex;
  final int pageSize;
  final Set<String> selectedIds;
  final bool syntheticScaleLoaded;
  final bool isLoading;
  final String? errorMessage;

  const AssetsState({
    required this.allAssets,
    this.query = '',
    this.categoryFilter = 'All',
    this.statusFilter,
    this.riskFilter,
    this.departmentFilter = 'All',
    this.sortField = AssetSortField.tag,
    this.sortAscending = true,
    this.pageIndex = 0,
    this.pageSize = 15,
    this.selectedIds = const {},
    this.syntheticScaleLoaded = false,
    this.isLoading = false,
    this.errorMessage,
  });

  AssetsState copyWith({
    List<Asset>? allAssets,
    String? query,
    String? categoryFilter,
    AssetStatus? statusFilter,
    bool clearStatusFilter = false,
    RiskClass? riskFilter,
    bool clearRiskFilter = false,
    String? departmentFilter,
    AssetSortField? sortField,
    bool? sortAscending,
    int? pageIndex,
    int? pageSize,
    Set<String>? selectedIds,
    bool? syntheticScaleLoaded,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AssetsState(
      allAssets: allAssets ?? this.allAssets,
      query: query ?? this.query,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      riskFilter: clearRiskFilter ? null : (riskFilter ?? this.riskFilter),
      departmentFilter: departmentFilter ?? this.departmentFilter,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      pageIndex: pageIndex ?? this.pageIndex,
      pageSize: pageSize ?? this.pageSize,
      selectedIds: selectedIds ?? this.selectedIds,
      syntheticScaleLoaded: syntheticScaleLoaded ?? this.syntheticScaleLoaded,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final assetRepositoryProvider = Provider<InMemoryAssetRepository>(
  (ref) => InMemoryAssetRepository(),
);

class AssetsNotifier extends StateNotifier<AssetsState> {
  final InMemoryAssetRepository _repo;
  final Ref _ref;

  AssetsNotifier(this._repo, this._ref)
      : super(AssetsState(allAssets: DemoSeed.buildAssets()));

  Future<void> refreshFromRepository() async {
    final mode = _ref.read(networkModeProvider);
    state = state.copyWith(isLoading: true, clearError: true);

    if (mode == NetworkSimulationMode.slow) {
      await Future<void>.delayed(const Duration(milliseconds: 1100));
    } else if (mode == NetworkSimulationMode.failing) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Simulated 503 Service Unavailable while fetching asset register.',
      );
      return;
    }

    final fetched = await _repo.fetchAll();
    final combined = state.syntheticScaleLoaded
        ? [...fetched, ...SyntheticAssetGenerator.generate(count: 1500)]
        : fetched;
    state = state.copyWith(allAssets: combined, isLoading: false, clearError: true);
  }

  void toggleSyntheticDataset(bool enable) {
    final base = DemoSeed.buildAssets();
    final nextList = enable
        ? [...base, ...SyntheticAssetGenerator.generate(count: 1500)]
        : base;
    state = state.copyWith(
      allAssets: nextList,
      syntheticScaleLoaded: enable,
      pageIndex: 0,
      selectedIds: const {},
    );
  }

  void setQuery(String q) => state = state.copyWith(query: q, pageIndex: 0);
  void setCategory(String cat) =>
      state = state.copyWith(categoryFilter: cat, pageIndex: 0);
  void setStatusFilter(AssetStatus? status) => state = state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        pageIndex: 0,
      );
  void setRiskFilter(RiskClass? risk) => state = state.copyWith(
        riskFilter: risk,
        clearRiskFilter: risk == null,
        pageIndex: 0,
      );
  void setDepartmentFilter(String dept) =>
      state = state.copyWith(departmentFilter: dept, pageIndex: 0);

  void clearAllFilters() {
    state = state.copyWith(
      query: '',
      categoryFilter: 'All',
      clearStatusFilter: true,
      clearRiskFilter: true,
      departmentFilter: 'All',
      pageIndex: 0,
    );
  }

  void setSort(AssetSortField field) {
    final ascending =
        state.sortField == field ? !state.sortAscending : true;
    state = state.copyWith(sortField: field, sortAscending: ascending, pageIndex: 0);
  }

  void setPageIndex(int index) => state = state.copyWith(pageIndex: index);
  void setPageSize(int size) => state = state.copyWith(pageSize: size, pageIndex: 0);

  void toggleSelection(String assetId) {
    final next = {...state.selectedIds};
    if (next.contains(assetId)) {
      next.remove(assetId);
    } else {
      next.add(assetId);
    }
    state = state.copyWith(selectedIds: next);
  }

  void selectPage(List<Asset> pageItems, bool select) {
    final next = {...state.selectedIds};
    for (final a in pageItems) {
      if (select) {
        next.add(a.id);
      } else {
        next.remove(a.id);
      }
    }
    state = state.copyWith(selectedIds: next);
  }

  void clearSelection() => state = state.copyWith(selectedIds: const {});

  Future<void> addAsset(Asset asset) async {
    await _repo.save(asset);
    state = state.copyWith(allAssets: [asset, ...state.allAssets], pageIndex: 0);
    final role = _ref.read(currentRoleProvider);
    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'Commissioned Asset',
          entityType: 'Asset',
          entityId: asset.assetTag,
          details: 'Added ${asset.name} to ${asset.department} (${asset.facility}).',
        );
  }

  void updateAssetStatus(String assetId, AssetStatus newStatus, {String? note}) {
    final role = _ref.read(currentRoleProvider);
    final updated = state.allAssets.map((a) {
      if (a.id != assetId) return a;
      final event = LifecycleEvent(
        id: 'le-${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        stage: 'Status Change',
        title: 'Status → ${newStatus.label}',
        actor: role.actorName,
        notes: note ?? 'Updated via Asset Lifecycle Console.',
      );
      return a.copyWith(
        status: newStatus,
        lifecycleEvents: [event, ...a.lifecycleEvents],
      );
    }).toList();
    state = state.copyWith(allAssets: updated);
    final target = updated.where((a) => a.id == assetId).firstOrNull;
    if (target != null) {
      _ref.read(auditLogProvider.notifier).record(
            actor: role.actorName,
            roleLabel: role.label,
            action: 'Updated Asset Status',
            entityType: 'Asset',
            entityId: target.assetTag,
            details: '${target.name} marked ${newStatus.label}.',
          );
    }
  }

  void logLifecycleEvent(String assetId, LifecycleEvent event, {AssetStatus? nextStatus}) {
    final role = _ref.read(currentRoleProvider);
    final updated = state.allAssets.map((a) {
      if (a.id != assetId) return a;
      return a.copyWith(
        status: nextStatus ?? a.status,
        lastMaintenanceDate:
            event.stage == 'Preventive Maintenance' || event.stage == 'Calibration'
                ? event.date
                : a.lastMaintenanceDate,
        nextMaintenanceDate:
            event.stage == 'Preventive Maintenance' || event.stage == 'Calibration'
                ? event.date.add(const Duration(days: 180))
                : a.nextMaintenanceDate,
        lifecycleEvents: [event, ...a.lifecycleEvents],
      );
    }).toList();
    state = state.copyWith(allAssets: updated);
    final target = updated.where((a) => a.id == assetId).firstOrNull;
    if (target != null) {
      _ref.read(auditLogProvider.notifier).record(
            actor: role.actorName,
            roleLabel: role.label,
            action: 'Lifecycle Event: ${event.stage}',
            entityType: 'Asset',
            entityId: target.assetTag,
            details: event.title,
          );
    }
  }

  void bulkUpdateStatus(AssetStatus status) {
    if (state.selectedIds.isEmpty) return;
    final role = _ref.read(currentRoleProvider);
    final count = state.selectedIds.length;
    final updated = state.allAssets.map((a) {
      if (!state.selectedIds.contains(a.id)) return a;
      return a.copyWith(status: status);
    }).toList();
    state = state.copyWith(allAssets: updated, selectedIds: const {});
    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'Bulk Status Update',
          entityType: 'Asset',
          entityId: '$count assets',
          details: 'Bulk transitioned $count selected assets to ${status.label}.',
        );
  }

  void resetToSeed() {
    _repo.resetToSeed();
    state = AssetsState(allAssets: DemoSeed.buildAssets());
  }
}

final assetsProvider = StateNotifierProvider<AssetsNotifier, AssetsState>(
  (ref) => AssetsNotifier(ref.watch(assetRepositoryProvider), ref),
);

/// Facility-scoped asset list (used by dashboard & selectors).
final facilityAssetsProvider = Provider<List<Asset>>((ref) {
  final assets = ref.watch(assetsProvider).allAssets;
  final facility = ref.watch(currentFacilityProvider);
  if (facility == 'All Facilities') return assets;
  return assets.where((a) => a.facility == facility).toList();
});

/// Filtered & sorted asset list for the Asset Register table.
final filteredAssetsProvider = Provider<List<Asset>>((ref) {
  final s = ref.watch(assetsProvider);
  final facility = ref.watch(currentFacilityProvider);
  final q = s.query.trim().toLowerCase();

  final filtered = s.allAssets.where((a) {
    if (facility != 'All Facilities' && a.facility != facility) return false;
    if (s.categoryFilter != 'All' && a.category != s.categoryFilter) return false;
    if (s.statusFilter != null && a.status != s.statusFilter) return false;
    if (s.riskFilter != null && a.riskClass != s.riskFilter) return false;
    if (s.departmentFilter != 'All' && a.department != s.departmentFilter) {
      return false;
    }
    if (q.isNotEmpty) {
      final matches = a.assetTag.toLowerCase().contains(q) ||
          a.name.toLowerCase().contains(q) ||
          a.serialNumber.toLowerCase().contains(q) ||
          a.department.toLowerCase().contains(q) ||
          a.location.toLowerCase().contains(q) ||
          a.manufacturer.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q);
      if (!matches) return false;
    }
    return true;
  }).toList();

  filtered.sort((a, b) {
    int cmp;
    switch (s.sortField) {
      case AssetSortField.tag:
        cmp = a.assetTag.compareTo(b.assetTag);
      case AssetSortField.name:
        cmp = a.name.compareTo(b.name);
      case AssetSortField.department:
        cmp = a.department.compareTo(b.department);
      case AssetSortField.risk:
        cmp = b.riskClass.weight.compareTo(a.riskClass.weight);
      case AssetSortField.nextPm:
        cmp = a.nextMaintenanceDate.compareTo(b.nextMaintenanceDate);
      case AssetSortField.status:
        cmp = a.status.label.compareTo(b.status.label);
    }
    return s.sortAscending ? cmp : -cmp;
  });

  return filtered;
});
