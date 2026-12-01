import '../../../core/data/demo_seed.dart';
import '../domain/work_order_entity.dart';
import '../domain/work_order_repository.dart';

class InMemoryWorkOrderRepository implements WorkOrderRepository {
  List<WorkOrder> _orders = DemoSeed.buildWorkOrders();

  @override
  Future<List<WorkOrder>> fetchAll() async => List.unmodifiable(_orders);

  @override
  Future<WorkOrder> save(WorkOrder order) async {
    final index = _orders.indexWhere((w) => w.id == order.id);
    if (index == -1) {
      _orders = [order, ..._orders];
    } else {
      final copy = [..._orders];
      copy[index] = order;
      _orders = copy;
    }
    return order;
  }

  void resetToSeed() {
    _orders = DemoSeed.buildWorkOrders();
  }
}
