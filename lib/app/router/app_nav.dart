import 'package:flutter/material.dart';

enum AppSection {
  dashboard('Overview', Icons.dashboard_rounded),
  assets('Asset Register', Icons.inventory_2_rounded),
  workOrders('Work Orders', Icons.build_circle_rounded),
  inspections('Inspections', Icons.fact_check_rounded),
  calibration('Calibration & PM', Icons.tune_rounded),
  inventory('Spare Parts', Icons.precision_manufacturing_rounded),
  documents('Evidence Vault', Icons.folder_shared_rounded),
  riskReports('Risk & Reports', Icons.shield_rounded),
  stressTest('Stress Test Lab', Icons.speed_rounded);

  const AppSection(this.label, this.icon);
  final String label;
  final IconData icon;
}
