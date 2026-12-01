import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../../assets/domain/asset_entity.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../domain/calibration_entity.dart';

class CalibrationNotifier extends StateNotifier<List<CalibrationRecord>> {
  final Ref _ref;
  CalibrationNotifier(this._ref) : super(DemoSeed.buildCalibrations());

  void logCalibration({
    required Asset asset,
    required String parameter,
    required String referenceStandard,
    required String expectedRange,
    required String measuredValue,
    required bool withinTolerance,
  }) {
    final role = _ref.read(currentRoleProvider);
    final now = DateTime.now();
    final record = CalibrationRecord(
      id: 'CAL-${906 + state.length}',
      assetId: asset.id,
      assetTag: asset.assetTag,
      assetName: asset.name,
      department: asset.department,
      facility: asset.facility,
      parameterMeasured: parameter,
      referenceStandard: referenceStandard,
      expectedRange: expectedRange,
      measuredValue: measuredValue,
      withinTolerance: withinTolerance,
      calibratedAt: now,
      nextDueAt: now.add(const Duration(days: 180)),
      performedBy: role.actorName,
      certificateNumber: 'CERT-${now.year}-${1000 + state.length}',
    );
    state = [record, ...state];

    _ref.read(assetsProvider.notifier).logLifecycleEvent(
          asset.id,
          LifecycleEvent(
            id: 'le-cal-${now.millisecondsSinceEpoch}',
            date: now,
            stage: 'Calibration',
            title: withinTolerance
                ? 'Calibration Passed (${record.certificateNumber})'
                : 'Calibration Out of Tolerance!',
            actor: role.actorName,
            notes: '$parameter: $measuredValue (Ref: $expectedRange)',
          ),
          nextStatus:
              withinTolerance ? AssetStatus.inService : AssetStatus.quarantined,
        );
  }

  void resetToSeed() => state = DemoSeed.buildCalibrations();
}

final calibrationProvider =
    StateNotifierProvider<CalibrationNotifier, List<CalibrationRecord>>(
  (ref) => CalibrationNotifier(ref),
);
