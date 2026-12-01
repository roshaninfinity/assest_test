/// User roles modeled after hospital clinical engineering & compliance workflows.
enum UserRole {
  clinicalEngineer(
    label: 'Clinical Engineer',
    shortName: 'Clin. Eng',
    actorName: 'Dr. M. Thomas (CE)',
    description:
        'Full administrative access: lifecycle changes, WO verification/closure, risk review, and restricted compliance docs.',
  ),
  biomedTech(
    label: 'Biomed Technician',
    shortName: 'Biomed Tech',
    actorName: 'S. Nair (CBET)',
    description:
        'Execute assigned work orders, run inspections, log calibrations, and consume spare parts. Cannot verify/close critical WOs or retire assets.',
  ),
  departmentNurse(
    label: 'Department Clinician',
    shortName: 'Clinician',
    actorName: 'R. Kapoor, RN (ICU)',
    description:
        'View equipment register, report new faults/work orders, and run daily pre-use checks. No edit access to risk, calibration, or restricted docs.',
  ),
  complianceAuditor(
    label: 'Compliance Auditor',
    shortName: 'Auditor',
    actorName: 'A. Fernandes (ISO QA)',
    description:
        'Read-only inspection of all asset lifecycles, audit trails, compliance reports, and evidence certificates.',
  );

  const UserRole({
    required this.label,
    required this.shortName,
    required this.actorName,
    required this.description,
  });

  final String label;
  final String shortName;
  final String actorName;
  final String description;
}

/// Centralized permission policy used by UI and domain transition checks.
///
/// In production, every check here must also be enforced independently by backend APIs.
class RolePermissions {
  const RolePermissions._();

  static bool canCreateOrEditAsset(UserRole role) =>
      role == UserRole.clinicalEngineer;

  static bool canRetireOrTransferAsset(UserRole role) =>
      role == UserRole.clinicalEngineer;

  static bool canCreateWorkOrder(UserRole role) =>
      role != UserRole.complianceAuditor;

  static bool canAssignWorkOrder(UserRole role) =>
      role == UserRole.clinicalEngineer;

  static bool canExecuteWorkOrder(UserRole role) =>
      role == UserRole.clinicalEngineer || role == UserRole.biomedTech;

  static bool canVerifyOrCloseWorkOrder(UserRole role) =>
      role == UserRole.clinicalEngineer;

  static bool canRunInspection(UserRole role) =>
      role != UserRole.complianceAuditor;

  static bool canLogCalibration(UserRole role) =>
      role == UserRole.clinicalEngineer || role == UserRole.biomedTech;

  static bool canManageInventory(UserRole role) =>
      role == UserRole.clinicalEngineer || role == UserRole.biomedTech;

  static bool canUploadDocuments(UserRole role) =>
      role == UserRole.clinicalEngineer || role == UserRole.biomedTech;

  static bool canViewRestrictedDocuments(UserRole role) =>
      role == UserRole.clinicalEngineer || role == UserRole.complianceAuditor;

  static bool canReviewRisk(UserRole role) =>
      role == UserRole.clinicalEngineer;

  static bool canBulkUpdateAssets(UserRole role) =>
      role == UserRole.clinicalEngineer;
}
