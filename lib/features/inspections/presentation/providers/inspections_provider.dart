import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/offline/offline_queue.dart';
import '../../../../core/state/session_provider.dart';
import '../../../assets/domain/asset_entity.dart';
import '../../../work_orders/domain/work_order_entity.dart';
import '../../../work_orders/presentation/providers/work_orders_provider.dart';
import '../../data/in_memory_inspection_repository.dart';
import '../../domain/inspection_entity.dart';

final inspectionRepositoryProvider = Provider<InMemoryInspectionRepository>(
  (ref) => InMemoryInspectionRepository(),
);

class InspectionsState {
  final List<InspectionTemplate> templates;
  final List<InspectionResponse> history;
  final String selectedTemplateId;
  final String selectedAssetId;
  final Map<String, InspectionAnswer> answers;
  final String notes;
  final List<String> attachments;

  const InspectionsState({
    required this.templates,
    required this.history,
    required this.selectedTemplateId,
    required this.selectedAssetId,
    this.answers = const {},
    this.notes = '',
    this.attachments = const [],
  });

  InspectionTemplate get activeTemplate =>
      templates.firstWhere((t) => t.id == selectedTemplateId, orElse: () => templates.first);

  InspectionsState copyWith({
    List<InspectionTemplate>? templates,
    List<InspectionResponse>? history,
    String? selectedTemplateId,
    String? selectedAssetId,
    Map<String, InspectionAnswer>? answers,
    String? notes,
    List<String>? attachments,
  }) {
    return InspectionsState(
      templates: templates ?? this.templates,
      history: history ?? this.history,
      selectedTemplateId: selectedTemplateId ?? this.selectedTemplateId,
      selectedAssetId: selectedAssetId ?? this.selectedAssetId,
      answers: answers ?? this.answers,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
    );
  }
}

class InspectionsNotifier extends StateNotifier<InspectionsState> {
  final InMemoryInspectionRepository _repo;
  final Ref _ref;

  InspectionsNotifier(this._repo, this._ref)
      : super(
          InspectionsState(
            templates: DemoSeed.buildInspectionTemplates(),
            history: DemoSeed.buildInspectionResponses(),
            selectedTemplateId: 'tpl-vent-pm',
            selectedAssetId: 'ast-003',
          ),
        );

  void selectTemplate(String templateId) {
    state = state.copyWith(
      selectedTemplateId: templateId,
      answers: const {},
      notes: '',
      attachments: const [],
    );
  }

  void selectAsset(String assetId) {
    state = state.copyWith(selectedAssetId: assetId);
  }

  void setAnswer(String questionId, CheckAnswerState answerState,
      {String? numericValue, String? note}) {
    final current = state.answers[questionId] ??
        InspectionAnswer(questionId: questionId, state: CheckAnswerState.unanswered);
    final updated = current.copyWith(
      state: answerState,
      numericValue: numericValue,
      note: note,
    );
    state = state.copyWith(answers: {...state.answers, questionId: updated});
  }

  void setNotes(String notes) => state = state.copyWith(notes: notes);

  void addMockAttachment(String fileName) {
    if (state.attachments.contains(fileName)) return;
    state = state.copyWith(attachments: [...state.attachments, fileName]);
  }

  void removeAttachment(String fileName) {
    state = state.copyWith(
      attachments: state.attachments.where((f) => f != fileName).toList(),
    );
  }

  bool isConditionalQuestionVisible(InspectionQuestion q) {
    if (q.conditionalOnQuestionId == null) return true;
    final parentAns = state.answers[q.conditionalOnQuestionId];
    return parentAns?.state == CheckAnswerState.failed;
  }

  List<InspectionQuestion> visibleQuestions() {
    return state.activeTemplate.questions
        .where(isConditionalQuestionVisible)
        .toList();
  }

  bool isReadyToSubmit() {
    for (final q in visibleQuestions()) {
      if (!q.required) continue;
      final ans = state.answers[q.id];
      if (ans == null || ans.state == CheckAnswerState.unanswered) return false;
      if (q.type == QuestionType.numericRange &&
          (ans.numericValue == null || ans.numericValue!.trim().isEmpty)) {
        return false;
      }
    }
    return true;
  }

  /// Submits inspection; generates a Corrective Work Order if any item failed;
  /// queues locally when in Offline Field Mode.
  ({InspectionResponse response, bool queuedOffline}) submitInspection(Asset asset) {
    final role = _ref.read(currentRoleProvider);
    final netMode = _ref.read(networkModeProvider);
    final visible = visibleQuestions();
    final collected = visible
        .map(
          (q) =>
              state.answers[q.id] ??
              InspectionAnswer(questionId: q.id, state: CheckAnswerState.unanswered),
        )
        .toList();

    final failedItems =
        collected.where((a) => a.state == CheckAnswerState.failed).toList();
    final passed = failedItems.isEmpty;

    String? generatedWoId;
    if (!passed && netMode != NetworkSimulationMode.offline) {
      final failedPrompts = failedItems
          .map((a) => visible.firstWhere((q) => q.id == a.questionId).prompt)
          .join('; ');
      generatedWoId = _ref.read(workOrdersProvider.notifier).createWorkOrder(
            asset: asset,
            type: WorkOrderType.corrective,
            priority: asset.riskClass == RiskClass.critical
                ? WorkOrderPriority.critical
                : WorkOrderPriority.high,
            description:
                'Auto-generated from failed inspection (${state.activeTemplate.title}): $failedPrompts. ${state.notes}'.trim(),
            dueInHours: 12,
          );
    }

    final now = DateTime.now();
    final isOffline = netMode == NetworkSimulationMode.offline;
    final response = InspectionResponse(
      id: 'INSP-${409 + state.history.length}',
      templateId: state.activeTemplate.id,
      templateTitle: state.activeTemplate.title,
      assetId: asset.id,
      assetTag: asset.assetTag,
      assetName: asset.name,
      performedBy: role.actorName,
      startedAt: now.subtract(const Duration(minutes: 6)),
      completedAt: now,
      answers: collected,
      passedOverall: passed,
      notes: state.notes,
      attachments: state.attachments,
      generatedWorkOrderId: generatedWoId,
      syncedToServer: !isOffline,
    );

    if (isOffline) {
      _ref.read(offlineQueueProvider.notifier).enqueue(
            QueuedOfflineAction(
              id: response.id,
              queuedAt: now,
              kind: 'Inspection',
              title: '${response.id} • ${asset.assetTag}',
              payloadSummary:
                  '${state.activeTemplate.title} (${passed ? "PASSED" : "FAILED"})',
            ),
          );
    } else {
      _repo.submitResponse(response);
    }

    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: isOffline
              ? 'Queued Inspection Offline'
              : (passed ? 'Passed Inspection' : 'Failed Inspection'),
          entityType: 'Inspection',
          entityId: response.id,
          details:
              '${asset.assetTag} (${state.activeTemplate.title})${generatedWoId != null ? " → Generated $generatedWoId" : ""}',
        );

    state = state.copyWith(
      history: [response, ...state.history],
      answers: const {},
      notes: '',
      attachments: const [],
    );

    return (response: response, queuedOffline: isOffline);
  }

  void syncQueuedInspections() {
    final role = _ref.read(currentRoleProvider);
    final updated = state.history
        .map((r) => r.syncedToServer ? r : r.copyWith(syncedToServer: true))
        .toList();
    state = state.copyWith(history: updated);
    _ref.read(offlineQueueProvider.notifier).clearAll();
    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'Synced Offline Queue',
          entityType: 'Sync',
          entityId: 'OFFLINE-BATCH',
          details: 'Synchronized pending field inspection drafts to server.',
        );
  }

  void resetToSeed() {
    _repo.resetToSeed();
    state = InspectionsState(
      templates: DemoSeed.buildInspectionTemplates(),
      history: DemoSeed.buildInspectionResponses(),
      selectedTemplateId: 'tpl-vent-pm',
      selectedAssetId: 'ast-003',
    );
  }
}

final inspectionsProvider =
    StateNotifierProvider<InspectionsNotifier, InspectionsState>(
  (ref) => InspectionsNotifier(ref.watch(inspectionRepositoryProvider), ref),
);
