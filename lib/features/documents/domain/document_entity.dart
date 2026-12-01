enum DocumentType {
  serviceManual('Service Manual'),
  calibrationCert('Calibration Certificate'),
  pmChecklist('PM Checklist'),
  electricalSafety('Electrical Safety Report'),
  warrantyContract('Warranty / SLA'),
  recallNotice('Safety / Recall Notice');

  const DocumentType(this.label);
  final String label;
}

enum DocumentAccessPolicy {
  allStaff('All Clinical Staff'),
  engineeringOnly('Engineering & QA'),
  restrictedAudit('Restricted (CE & Auditor)');

  const DocumentAccessPolicy(this.label);
  final String label;
}

enum DocumentExpiryState {
  valid('Valid'),
  expiringSoon('Expiring Soon'),
  expired('Expired'),
  noExpiry('No Expiry');

  const DocumentExpiryState(this.label);
  final String label;
}

class EvidenceDocument {
  final String id;
  final String assetId;
  final String assetTag;
  final String assetName;
  final String title;
  final DocumentType documentType;
  final String fileName;
  final String fileSizeLabel;
  final DateTime uploadedAt;
  final String uploadedBy;
  final DateTime? expiryDate;
  final DocumentAccessPolicy accessPolicy;
  final String summary;

  const EvidenceDocument({
    required this.id,
    required this.assetId,
    required this.assetTag,
    required this.assetName,
    required this.title,
    required this.documentType,
    required this.fileName,
    required this.fileSizeLabel,
    required this.uploadedAt,
    required this.uploadedBy,
    required this.expiryDate,
    required this.accessPolicy,
    required this.summary,
  });

  DocumentExpiryState get expiryState {
    if (expiryDate == null) return DocumentExpiryState.noExpiry;
    final now = DateTime.now();
    if (expiryDate!.isBefore(now)) return DocumentExpiryState.expired;
    if (expiryDate!.difference(now).inDays <= 30) {
      return DocumentExpiryState.expiringSoon;
    }
    return DocumentExpiryState.valid;
  }
}
