import 'work_order_entity.dart';

abstract class WorkOrderRepository {
  Future<List<WorkOrder>> fetchAll();
  Future<WorkOrder> save(WorkOrder order);
}
