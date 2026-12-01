import 'package:flutter_riverpod/flutter_riverpod.dart';

enum StressCheckStatus { pending, passed, failed }

class StressCheckItem {
  final String id;
  final String section;
  final String title;
  final String guidance;
  final StressCheckStatus status;

  const StressCheckItem({
    required this.id,
    required this.section,
    required this.title,
    required this.guidance,
    this.status = StressCheckStatus.pending,
  });

  StressCheckItem copyWith({StressCheckStatus? status}) => StressCheckItem(
        id: id,
        section: section,
        title: title,
        guidance: guidance,
        status: status ?? this.status,
      );
}

class StressTestNotifier extends StateNotifier<List<StressCheckItem>> {
  StressTestNotifier() : super(_initialItems);

  static const _initialItems = [
    StressCheckItem(
      id: 'st-1',
      section: 'A. Asset Register',
      title: 'Load 1,500+ simulated assets without UI freeze',
      guidance: 'Toggle 1,500+ Synthetic Fleet and paginate/scroll table.',
    ),
    StressCheckItem(
      id: 'st-2',
      section: 'A. Asset Register',
      title: 'Combine search + category + status + risk + department filters',
      guidance: 'Verify multi-facet filtering and Clear Filters preserves sort.',
    ),
    StressCheckItem(
      id: 'st-3',
      section: 'A. Asset Register',
      title: 'Simulated loading, API 503 error, and retry recovery',
      guidance: 'Switch Network Mode to API Error, click Refresh, then Retry.',
    ),
    StressCheckItem(
      id: 'st-4',
      section: 'B. Asset Detail',
      title: 'Inspect lifecycle timeline, evidence vault & add transfer/PM event',
      guidance: 'Open any asset dialog and inspect all 4 tabs.',
    ),
    StressCheckItem(
      id: 'st-5',
      section: 'C. Work Orders',
      title: 'Enforce Reported → Assigned → In Progress → Completed → Verified → Closed',
      guidance: 'Verify invalid jumps and short resolutions are rejected.',
    ),
    StressCheckItem(
      id: 'st-6',
      section: 'D. Inspections',
      title: 'Required validation, conditional follow-up & auto-WO on failure',
      guidance: 'Fail Q3 on Ventilator check to reveal Q4 and auto-create a WO.',
    ),
    StressCheckItem(
      id: 'st-7',
      section: 'D. Offline Sync',
      title: 'Queue inspection in Offline Field Mode & sync upon reconnection',
      guidance: 'Switch to Offline Mode, submit checklist, then Sync Queue.',
    ),
    StressCheckItem(
      id: 'st-8',
      section: 'E. Permissions',
      title: 'Switch Roles (Clinician vs Biomed Tech vs Auditor vs CE)',
      guidance: 'Confirm restricted docs & closure actions enforce RBAC rules.',
    ),
  ];

  void setStatus(String id, StressCheckStatus status) {
    state = state
        .map((item) => item.id == id ? item.copyWith(status: status) : item)
        .toList();
  }

  void reset() => state = _initialItems;
}

final stressTestProvider =
    StateNotifierProvider<StressTestNotifier, List<StressCheckItem>>(
  (ref) => StressTestNotifier(),
);
