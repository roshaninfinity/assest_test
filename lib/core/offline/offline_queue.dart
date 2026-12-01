import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simulated API / connectivity mode for stress testing loading, retry, and offline queue UX.
enum NetworkSimulationMode {
  online('Online (Fast)', 'Normal instant in-memory responses'),
  slow('Slow 3G / High Latency', 'Simulates 1.2s API round-trip latency'),
  failing('API Error / Timeout', 'Simulates 503 backend unavailability with retry'),
  offline('Offline Field Mode', 'Queues inspections & drafts locally until reconnected');

  const NetworkSimulationMode(this.label, this.description);
  final String label;
  final String description;
}

class QueuedOfflineAction {
  final String id;
  final DateTime queuedAt;
  final String kind;
  final String title;
  final String payloadSummary;
  final bool hasConflict;

  const QueuedOfflineAction({
    required this.id,
    required this.queuedAt,
    required this.kind,
    required this.title,
    required this.payloadSummary,
    this.hasConflict = false,
  });
}

class OfflineQueueNotifier extends StateNotifier<List<QueuedOfflineAction>> {
  OfflineQueueNotifier() : super(const []);

  void enqueue(QueuedOfflineAction action) {
    state = [action, ...state];
  }

  void remove(String id) {
    state = state.where((item) => item.id != id).toList();
  }

  void clearAll() {
    state = const [];
  }
}
