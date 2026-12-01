import 'asset_entity.dart';

/// Repository abstraction separating presentation state from future REST/GraphQL APIs.
abstract class AssetRepository {
  Future<List<Asset>> fetchAll();
  Future<Asset> save(Asset asset);
  Future<List<Asset>> bulkUpdateStatus(List<String> assetIds, AssetStatus status);
}
