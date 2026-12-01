import 'package:flutter/material.dart';

import '../../features/assets/domain/asset_entity.dart';
import '../../features/calibration/domain/calibration_entity.dart';
import '../../features/documents/domain/document_entity.dart';
import '../../features/work_orders/domain/work_order_entity.dart';

String formatShortDate(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '${dt.year}-$m-$d';
}

String formatDateTime(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return '${formatShortDate(dt)} $h:$min';
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color.withValues(alpha: isDark ? 0.24 : 0.12);
    final fg = isDark ? color.withValues(alpha: 0.95) : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

Color riskColor(RiskClass risk) => switch (risk) {
      RiskClass.critical => const Color(0xFFC62828),
      RiskClass.high => const Color(0xFFEF6C00),
      RiskClass.medium => const Color(0xFF0277BD),
      RiskClass.low => const Color(0xFF2E7D32),
    };

Color assetStatusColor(AssetStatus status) => switch (status) {
      AssetStatus.inService => const Color(0xFF1F8A5B),
      AssetStatus.underRepair => const Color(0xFFC62828),
      AssetStatus.pmDue => const Color(0xFFD9822B),
      AssetStatus.quarantined => const Color(0xFF7B1FA2),
      AssetStatus.decommissioned => const Color(0xFF607D8B),
    };

Color workOrderStatusColor(WorkOrderStatus status) => switch (status) {
      WorkOrderStatus.reported => const Color(0xFFC62828),
      WorkOrderStatus.assigned => const Color(0xFFD9822B),
      WorkOrderStatus.inProgress => const Color(0xFF1E6FA8),
      WorkOrderStatus.completed => const Color(0xFF00897B),
      WorkOrderStatus.verified => const Color(0xFF2E7D32),
      WorkOrderStatus.closed => const Color(0xFF546E7A),
    };

Color workOrderPriorityColor(WorkOrderPriority p) => switch (p) {
      WorkOrderPriority.critical => const Color(0xFFC62828),
      WorkOrderPriority.high => const Color(0xFFEF6C00),
      WorkOrderPriority.medium => const Color(0xFF1E6FA8),
      WorkOrderPriority.low => const Color(0xFF455A64),
    };

Color calibrationStatusColor(CalibrationStatus s) => switch (s) {
      CalibrationStatus.valid => const Color(0xFF1F8A5B),
      CalibrationStatus.dueSoon => const Color(0xFFD9822B),
      CalibrationStatus.overdue => const Color(0xFFC62828),
      CalibrationStatus.outOfTolerance => const Color(0xFF8E24AA),
    };

Color docExpiryColor(DocumentExpiryState s) => switch (s) {
      DocumentExpiryState.valid => const Color(0xFF1F8A5B),
      DocumentExpiryState.expiringSoon => const Color(0xFFD9822B),
      DocumentExpiryState.expired => const Color(0xFFC62828),
      DocumentExpiryState.noExpiry => const Color(0xFF546E7A),
    };

class KpiMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const KpiMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 225,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 22, color: color),
                    ),
                    const Spacer(),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 16),
                  FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
