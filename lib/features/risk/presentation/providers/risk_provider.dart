import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../domain/risk_entity.dart';

class RiskNotifier extends StateNotifier<List<RiskAssessment>> {
  final Ref _ref;
  RiskNotifier(this._ref) : super(DemoSeed.buildRisks());

  void updateRisk({
    required String riskId,
    required int probability,
    required int consequence,
    required String mitigation,
    required String residualControls,
  }) {
    final role = _ref.read(currentRoleProvider);
    RiskAssessment? updatedItem;
    state = state.map((r) {
      if (r.id != riskId) return r;
      updatedItem = r.copyWith(
        probability: probability,
        consequence: consequence,
        mitigation: mitigation,
        residualControls: residualControls,
        reviewedAt: DateTime.now(),
        reviewer: role.actorName,
      );
      return updatedItem!;
    }).toList();

    if (updatedItem != null) {
      _ref.read(auditLogProvider.notifier).record(
            actor: role.actorName,
            roleLabel: role.label,
            action: 'Reviewed Risk Assessment',
            entityType: 'Risk',
            entityId: updatedItem!.id,
            details:
                '${updatedItem!.assetTag} risk score updated to ${updatedItem!.score} (${updatedItem!.band}).',
          );
    }
  }

  void resetToSeed() => state = DemoSeed.buildRisks();
}

final riskProvider = StateNotifierProvider<RiskNotifier, List<RiskAssessment>>(
  (ref) => RiskNotifier(ref),
);
