enum CalibrationStatus {
  valid('Calibrated'),
  dueSoon('Due Soon'),
  overdue('Overdue'),
  outOfTolerance('Out of Tolerance');

  const CalibrationStatus(this.label);
  final String label;
}

class CalibrationRecord {
  final String id;
  final String assetId;
  final String assetTag;
  final String assetName;
  final String department;
  final String facility;
  final String parameterMeasured;
  final String referenceStandard;
  final String expectedRange;
  final String measuredValue;
  final bool withinTolerance;
  final DateTime calibratedAt;
  final DateTime nextDueAt;
  final String performedBy;
  final String certificateNumber;

  const CalibrationRecord({
    required this.id,
    required this.assetId,
    required this.assetTag,
    required this.assetName,
    required this.department,
    required this.facility,
    required this.parameterMeasured,
    required this.referenceStandard,
    required this.expectedRange,
    required this.measuredValue,
    required this.withinTolerance,
    required this.calibratedAt,
    required this.nextDueAt,
    required this.performedBy,
    required this.certificateNumber,
  });

  CalibrationStatus get status {
    if (!withinTolerance) return CalibrationStatus.outOfTolerance;
    final now = DateTime.now();
    if (nextDueAt.isBefore(now)) return CalibrationStatus.overdue;
    if (nextDueAt.difference(now).inDays <= 30) return CalibrationStatus.dueSoon;
    return CalibrationStatus.valid;
  }
}
