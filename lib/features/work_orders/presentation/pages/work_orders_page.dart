import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../domain/work_order_entity.dart';
import '../providers/work_orders_provider.dart';
import '../widgets/work_order_dialogs.dart';

class WorkOrdersPage extends ConsumerStatefulWidget {
  const WorkOrdersPage({super.key});

  @override
  ConsumerState<WorkOrdersPage> createState() => _WorkOrdersPageState();
}

class _WorkOrdersPageState extends ConsumerState<WorkOrdersPage> {
  bool _kanbanView = true;
  bool _overdueOnly = false;
  WorkOrderPriority? _priorityFilter;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(facilityWorkOrdersProvider).where((w) {
      if (_overdueOnly && !w.isOverdue) return false;
      if (_priorityFilter != null && w.priority != _priorityFilter) return false;
      return true;
    }).toList();

    final role = ref.watch(currentRoleProvider);
    final canCreate = RolePermissions.canCreateWorkOrder(role);
    final isNarrow = MediaQuery.sizeOf(context).width < 820;

    return Padding(
      padding: EdgeInsets.all(isNarrow ? 14 : 20),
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
                    'Maintenance Work Orders',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Enforced lifecycle: Reported → Assigned → In Progress → Completed → Verified → Closed',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.view_kanban_outlined, size: 18),
                        label: Text('Board'),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.list_alt_rounded, size: 18),
                        label: Text('List'),
                      ),
                    ],
                    selected: {_kanbanView},
                    onSelectionChanged: (s) => setState(() => _kanbanView = s.first),
                  ),
                  FilterChip(
                    label: const Text('Overdue Only'),
                    selected: _overdueOnly,
                    onSelected: (v) => setState(() => _overdueOnly = v),
                  ),
                  DropdownButton<WorkOrderPriority?>(
                    value: _priorityFilter,
                    hint: const Text('Priority'),
                    items: [
                      const DropdownMenuItem<WorkOrderPriority?>(
                        value: null,
                        child: Text('All Priorities'),
                      ),
                      ...WorkOrderPriority.values.map(
                        (p) => DropdownMenuItem<WorkOrderPriority?>(
                          value: p,
                          child: Text(p.label),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _priorityFilter = v),
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New Work Order'),
                    onPressed: canCreate
                        ? () => showCreateWorkOrderDialog(context)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: orders.isEmpty
                ? EmptyStateCard(
                    icon: Icons.build_circle_outlined,
                    title: 'No Matching Work Orders',
                    message: 'Clear filters or report a new maintenance work order.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _overdueOnly = false;
                      _priorityFilter = null;
                    }),
                  )
                : _kanbanView
                    ? _KanbanBoard(orders: orders)
                    : _ListQueue(orders: orders),
          ),
        ],
      ),
    );
  }
}

class _KanbanBoard extends StatelessWidget {
  final List<WorkOrder> orders;
  const _KanbanBoard({required this.orders});

  @override
  Widget build(BuildContext context) {
    final stages = [
      WorkOrderStatus.reported,
      WorkOrderStatus.assigned,
      WorkOrderStatus.inProgress,
      WorkOrderStatus.completed,
      WorkOrderStatus.verified,
      WorkOrderStatus.closed,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final status in stages)
            Builder(
              builder: (context) {
                final columnItems =
                    orders.where((o) => o.status == status).toList();
                return Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusPill(
                            label: status.label,
                            color: workOrderStatusColor(status),
                          ),
                          const Spacer(),
                          Text(
                            '${columnItems.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: columnItems.isEmpty
                            ? Center(
                                child: Text(
                                  'No items',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: columnItems.length,
                                itemBuilder: (ctx, i) =>
                                    _WorkOrderCard(order: columnItems[i]),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _WorkOrderCard extends StatelessWidget {
  final WorkOrder order;
  const _WorkOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showWorkOrderDetailDialog(context, order.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    order.id,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const Spacer(),
                  StatusPill(
                    label: order.priority.label,
                    color: workOrderPriorityColor(order.priority),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${order.assetTag} • ${order.assetName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                order.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_outline, size: 14, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.assignedTo,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                  if (order.isOverdue)
                    const StatusPill(
                      label: 'OVERDUE',
                      color: Color(0xFFC62828),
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

class _ListQueue extends StatelessWidget {
  final List<WorkOrder> orders;
  const _ListQueue({required this.orders});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, idx) {
        final w = orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text('${w.id} • ${w.assetTag} • ${w.assetName}'),
            subtitle: Text(
              '${w.type.label} • Assigned: ${w.assignedTo} • Due: ${formatDateTime(w.dueAt)}\n${w.description}',
            ),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 6,
              children: [
                if (w.isOverdue)
                  const StatusPill(label: 'OVERDUE', color: Color(0xFFC62828)),
                StatusPill(
                  label: w.priority.label,
                  color: workOrderPriorityColor(w.priority),
                ),
                StatusPill(
                  label: w.status.label,
                  color: workOrderStatusColor(w.status),
                ),
              ],
            ),
            onTap: () => showWorkOrderDetailDialog(context, w.id),
          ),
        );
      },
    );
  }
}
