class RiskAssessment {
  final String id;
  final String assetId;
  final String assetTag;
  final String assetName;
  final String department;
  final String hazardDescription;
  final int probability; // 1-5
  final int consequence; // 1-5
  final String mitigation;
  final String residualControls;
  final DateTime reviewedAt;
  final String reviewer;

  const RiskAssessment({
    required this.id,
    required this.assetId,
    required this.assetTag,
    required this.assetName,
    required this.department,
    required this.hazardDescription,
    required this.probability,
    required this.consequence,
    required this.mitigation,
    required this.residualControls,
    required this.reviewedAt,
    required this.reviewer,
  });

  int get score => probability * consequence;

  String get band {
    if (score >= 15) return 'Critical';
    if (score >= 9) return 'High';
    if (score >= 4) return 'Medium';
    return 'Low';
  }

  RiskAssessment copyWith({
    int? probability,
    int? consequence,
    String? mitigation,
    String? residualControls,
    DateTime? reviewedAt,
    String? reviewer,
  }) {
    return RiskAssessment(
      id: id,
      assetId: assetId,
      assetTag: assetTag,
      assetName: assetName,
      department: department,
      hazardDescription: hazardDescription,
      probability: probability ?? this.probability,
      consequence: consequence ?? this.consequence,
      mitigation: mitigation ?? this.mitigation,
      residualControls: residualControls ?? this.residualControls,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewer: reviewer ?? this.reviewer,
    );
  }
}
