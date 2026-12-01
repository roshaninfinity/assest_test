import '../../../core/data/demo_seed.dart';
import '../domain/asset_entity.dart';
import '../domain/asset_repository.dart';

class InMemoryAssetRepository implements AssetRepository {
  List<Asset> _items = DemoSeed.buildAssets();

  @override
  Future<List<Asset>> fetchAll() async => List.unmodifiable(_items);

  @override
  Future<Asset> save(Asset asset) async {
    final index = _items.indexWhere((a) => a.id == asset.id);
    if (index == -1) {
      _items = [asset, ..._items];
    } else {
      final copy = [..._items];
      copy[index] = asset;
      _items = copy;
    }
    return asset;
  }

  @override
  Future<List<Asset>> bulkUpdateStatus(List<String> assetIds, AssetStatus status) async {
    _items = _items
        .map((a) => assetIds.contains(a.id) ? a.copyWith(status: status) : a)
        .toList();
    return List.unmodifiable(_items);
  }

  void resetToSeed() {
    _items = DemoSeed.buildAssets();
  }
}
