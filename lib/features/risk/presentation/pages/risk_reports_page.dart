import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/demo_dialogs.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../../work_orders/presentation/providers/work_orders_provider.dart';
import '../../domain/risk_entity.dart';
import '../providers/risk_provider.dart';

class RiskReportsPage extends ConsumerWidget {
  const RiskReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final risks = ref.watch(riskProvider);
    final assets = ref.watch(facilityAssetsProvider);
    final orders = ref.watch(facilityWorkOrdersProvider);
    final role = ref.watch(currentRoleProvider);
    final canReview = RolePermissions.canReviewRisk(role);
    final isNarrow = MediaQuery.sizeOf(context).width < 900;

    return ListView(
      padding: EdgeInsets.all(isNarrow ? 14 : 24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clinical Risk Matrix & Compliance Reports',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  '5×5 Probability × Consequence scoring, hazard mitigations & executive compliance export',
                  style: TextStyle(fontSize: 12.5),
                ),
              ],
            ),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.summarize_outlined, size: 18),
              label: const Text('Export Compliance Report'),
              onPressed: () {
                final criticalCount =
                    risks.where((r) => r.band == 'Critical').length;
                final report = '''
HOSPITAL ASSET LIFECYCLE COMPLIANCE SUMMARY
Generated: ${formatDateTime(DateTime.now())}
Active Role: ${role.label} (${role.actorName})
------------------------------------------------------------
Managed Fleet Count : ${assets.length}
Open Work Orders    : ${orders.where((w) => !w.isClosedOrVerified).length}
Critical Risk Items : $criticalCount
------------------------------------------------------------
TOP RISK MITIGATIONS:
${risks.map((r) => "- [${r.band.toUpperCase()} ${r.score}] ${r.assetTag} (${r.assetName}): ${r.hazardDescription} | Control: ${r.mitigation}").join('\n')}
''';
                showExportPreviewDialog(
                  context,
                  title: 'Executive Compliance & Risk Snapshot',
                  content: report,
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        Flex(
          direction: isNarrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: isNarrow ? 0 : 2,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '5×5 Risk Matrix (Probability × Consequence)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _RiskHeatmap(risks: risks),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: isNarrow ? 0 : 16, height: isNarrow ? 16 : 0),
            Expanded(
              flex: isNarrow ? 0 : 3,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Active Clinical Hazard Register',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      for (final r in risks)
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(
                              '${r.assetTag} • ${r.assetName}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'Hazard: ${r.hazardDescription}\n'
                              'Mitigation: ${r.mitigation}\n'
                              'Reviewed ${formatShortDate(r.reviewedAt)} by ${r.reviewer}',
                            ),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusPill(
                                  label: '${r.band} (${r.score})',
                                  color: _bandColor(r.band),
                                ),
                                const SizedBox(height: 4),
                                if (canReview)
                                  Text(
                                    'Tap to review',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                            onTap: canReview
                                ? () => _showReviewRiskDialog(context, ref, r)
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _bandColor(String band) => switch (band) {
        'Critical' => const Color(0xFFC62828),
        'High' => const Color(0xFFEF6C00),
        'Medium' => const Color(0xFF0277BD),
        _ => const Color(0xFF2E7D32),
      };

  void _showReviewRiskDialog(
    BuildContext context,
    WidgetRef ref,
    RiskAssessment r,
  ) {
    int prob = r.probability;
    int cons = r.consequence;
    final mitCtrl = TextEditingController(text: r.mitigation);
    final resCtrl = TextEditingController(text: r.residualControls);

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('Review Risk • ${r.assetTag}'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.hazardDescription, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: prob,
                          decoration: const InputDecoration(labelText: 'Probability (1-5)'),
                          items: [1, 2, 3, 4, 5]
                              .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                              .toList(),
                          onChanged: (v) => setModalState(() => prob = v ?? prob),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: cons,
                          decoration: const InputDecoration(labelText: 'Consequence (1-5)'),
                          items: [1, 2, 3, 4, 5]
                              .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                              .toList(),
                          onChanged: (v) => setModalState(() => cons = v ?? cons),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Calculated Risk Score: ${prob * cons}'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: mitCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Mitigation Plan'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: resCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Residual Controls'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                ref.read(riskProvider.notifier).updateRisk(
                      riskId: r.id,
                      probability: prob,
                      consequence: cons,
                      mitigation: mitCtrl.text.trim(),
                      residualControls: resCtrl.text.trim(),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Save Review'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskHeatmap extends StatelessWidget {
  final List<RiskAssessment> risks;
  const _RiskHeatmap({required this.risks});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int p = 5; p >= 1; p--)
          Row(
            children: [
              SizedBox(
                width: 34,
                child: Text('P$p', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              for (int c = 1; c <= 5; c++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final score = p * c;
                      final count = risks
                          .where((r) => r.probability == p && r.consequence == c)
                          .length;
                      final cellColor = score >= 15
                          ? const Color(0xFFC62828)
                          : score >= 9
                              ? const Color(0xFFEF6C00)
                              : score >= 4
                                  ? const Color(0xFFF9A825)
                                  : const Color(0xFF2E7D32);

                      return Container(
                        height: 48,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: cellColor.withValues(alpha: count > 0 ? 0.85 : 0.25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            count > 0 ? '$count' : '$score',
                            style: TextStyle(
                              fontWeight: count > 0 ? FontWeight.w800 : FontWeight.w500,
                              color: count > 0 ? Colors.white : null,
                              fontSize: count > 0 ? 15 : 11,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: 34),
            for (int c = 1; c <= 5; c++)
              Expanded(
                child: Center(
                  child: Text('C$c', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Bold numbers = active asset risks in cell; faded numbers = matrix score',
          style: TextStyle(
            fontSize: 11.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
