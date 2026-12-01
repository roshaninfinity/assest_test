class SparePart {
  final String id;
  final String sku;
  final String name;
  final String category;
  final String compatibleModels;
  final String warehouseLocation;
  final int quantityOnHand;
  final int reorderPoint;
  final double unitCostUsd;
  final String supplier;
  final DateTime lastRestocked;

  const SparePart({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.compatibleModels,
    required this.warehouseLocation,
    required this.quantityOnHand,
    required this.reorderPoint,
    required this.unitCostUsd,
    required this.supplier,
    required this.lastRestocked,
  });

  bool get isOutOfStock => quantityOnHand <= 0;
  bool get isLowStock => quantityOnHand > 0 && quantityOnHand <= reorderPoint;

  SparePart copyWith({
    int? quantityOnHand,
    DateTime? lastRestocked,
  }) {
    return SparePart(
      id: id,
      sku: sku,
      name: name,
      category: category,
      compatibleModels: compatibleModels,
      warehouseLocation: warehouseLocation,
      quantityOnHand: quantityOnHand ?? this.quantityOnHand,
      reorderPoint: reorderPoint,
      unitCostUsd: unitCostUsd,
      supplier: supplier,
      lastRestocked: lastRestocked ?? this.lastRestocked,
    );
  }
}
