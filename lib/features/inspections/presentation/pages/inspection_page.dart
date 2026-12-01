import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/offline/offline_queue.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../../work_orders/presentation/widgets/work_order_dialogs.dart';
import '../../domain/inspection_entity.dart';
import '../providers/inspections_provider.dart';

class InspectionPage extends ConsumerStatefulWidget {
  const InspectionPage({super.key});

  @override
  ConsumerState<InspectionPage> createState() => _InspectionPageState();
}

class _InspectionPageState extends ConsumerState<InspectionPage> {
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inspState = ref.watch(inspectionsProvider);
    final notifier = ref.read(inspectionsProvider.notifier);
    final assets = ref.watch(assetsProvider).allAssets.take(30).toList();
    final role = ref.watch(currentRoleProvider);
    final netMode = ref.watch(networkModeProvider);
    final offlineQueue = ref.watch(offlineQueueProvider);
    final canRun = RolePermissions.canRunInspection(role);

    final selectedAsset = assets
        .where((a) => a.id == inspState.selectedAssetId)
        .firstOrNull ??
        assets.first;

    final visibleQuestions = notifier.visibleQuestions();
    final answeredCount = visibleQuestions.where((q) {
      final a = inspState.answers[q.id];
      return a != null && a.state != CheckAnswerState.unanswered;
    }).length;
    final hasAnyFailure = visibleQuestions.any(
      (q) => inspState.answers[q.id]?.state == CheckAnswerState.failed,
    );
    final ready = canRun && notifier.isReadyToSubmit();
    final isNarrow = MediaQuery.sizeOf(context).width < 920;

    return ListView(
      padding: EdgeInsets.all(isNarrow ? 14 : 24),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dynamic Safety & PM Inspections',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Required validation, conditional follow-up rules, numeric tolerances, offline queue & auto-WO creation',
                  style: TextStyle(fontSize: 12.5),
                ),
              ],
            ),
            if (offlineQueue.isNotEmpty)
              FilledButton.icon(
                icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                label: Text('Sync ${offlineQueue.length} Queued Draft(s)'),
                onPressed: () {
                  ref.read(networkModeProvider.notifier).state =
                      NetworkSimulationMode.online;
                  notifier.syncQueuedInspections();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Offline inspection queue synced to server.'),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 14),

        if (netMode == NetworkSimulationMode.offline)
          Card(
            color: Colors.amber.withValues(alpha: 0.16),
            margin: const EdgeInsets.only(bottom: 14),
            child: const ListTile(
              leading: Icon(Icons.wifi_off_rounded, color: Colors.amber),
              title: Text(
                'Offline Field Mode Active',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Completed inspections will be queued locally on device and synced when connectivity returns.',
              ),
            ),
          ),

        Flex(
          direction: isNarrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: isNarrow ? 0 : 3,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 300,
                            child: DropdownButtonFormField<String>(
                              initialValue: inspState.selectedTemplateId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Inspection Template',
                              ),
                              items: inspState.templates
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t.id,
                                      child: Text('${t.title} (${t.revision})'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) notifier.selectTemplate(v);
                              },
                            ),
                          ),
                          SizedBox(
                            width: 280,
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedAsset.id,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Target Equipment',
                              ),
                              items: assets
                                  .map(
                                    (a) => DropdownMenuItem(
                                      value: a.id,
                                      child: Text('${a.assetTag} • ${a.name}'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) notifier.selectAsset(v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(
                        value: visibleQuestions.isEmpty
                            ? 0
                            : answeredCount / visibleQuestions.length,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '$answeredCount / ${visibleQuestions.length} steps completed',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          if (hasAnyFailure)
                            const StatusPill(
                              label: 'Failure Detected → Will Auto-Open Work Order',
                              color: Color(0xFFC62828),
                              icon: Icons.warning_amber_rounded,
                            ),
                        ],
                      ),
                      const Divider(height: 22),

                      for (final q in visibleQuestions)
                        _QuestionRow(
                          question: q,
                          answer: inspState.answers[q.id],
                          enabled: canRun,
                          onAnswer: (st, {numericValue}) => notifier.setAnswer(
                            q.id,
                            st,
                            numericValue: numericValue,
                          ),
                        ),

                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesCtrl,
                        enabled: canRun,
                        maxLines: 2,
                        onChanged: notifier.setNotes,
                        decoration: const InputDecoration(
                          labelText: 'Inspector Observations / Fault Notes',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.attach_file, size: 18),
                            label: const Text('Attach Fluke Test Log'),
                            onPressed: canRun
                                ? () => notifier.addMockAttachment(
                                    'fluke_safety_${selectedAsset.assetTag.toLowerCase()}.pdf')
                                : null,
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: const Text('Attach Chassis Photo'),
                            onPressed: canRun
                                ? () => notifier.addMockAttachment(
                                    'photo_${selectedAsset.assetTag.toLowerCase()}.jpg')
                                : null,
                          ),
                          for (final att in inspState.attachments)
                            Chip(
                              label: Text(att),
                              onDeleted:
                                  canRun ? () => notifier.removeAttachment(att) : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.icon(
                            icon: Icon(
                              netMode == NetworkSimulationMode.offline
                                  ? Icons.save_alt_rounded
                                  : Icons.check_circle_outline_rounded,
                            ),
                            label: Text(
                              netMode == NetworkSimulationMode.offline
                                  ? 'Queue Inspection Offline'
                                  : 'Submit Inspection',
                            ),
                            onPressed: ready
                                ? () {
                                    final result =
                                        notifier.submitInspection(selectedAsset);
                                    _notesCtrl.clear();
                                    final msg = result.queuedOffline
                                        ? '${result.response.id} saved to Offline Queue.'
                                        : result.response.generatedWorkOrderId != null
                                            ? '${result.response.id} failed — auto-created ${result.response.generatedWorkOrderId}!'
                                            : '${result.response.id} passed and recorded.';
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  }
                                : null,
                          ),
                          if (!canRun)
                            Text(
                              'Read-only for ${role.label}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            )
                          else if (!ready)
                            Text(
                              'Complete all required checks to submit',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: isNarrow ? 0 : 16, height: isNarrow ? 16 : 0),
            Expanded(
              flex: isNarrow ? 0 : 2,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Inspection Log',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      for (final r in inspState.history)
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text('${r.id} • ${r.assetTag}'),
                            subtitle: Text(
                              '${r.templateTitle}\nBy ${r.performedBy} • ${formatDateTime(r.completedAt)}',
                            ),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusPill(
                                  label: r.passedOverall ? 'PASSED' : 'FAILED',
                                  color: r.passedOverall
                                      ? const Color(0xFF1F8A5B)
                                      : const Color(0xFFC62828),
                                ),
                                const SizedBox(height: 4),
                                if (!r.syncedToServer)
                                  const Text(
                                    'Queued Offline',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.amber,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                else if (r.generatedWorkOrderId != null)
                                  InkWell(
                                    onTap: () => showWorkOrderDetailDialog(
                                      context,
                                      r.generatedWorkOrderId!,
                                    ),
                                    child: Text(
                                      '→ ${r.generatedWorkOrderId}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuestionRow extends StatefulWidget {
  final InspectionQuestion question;
  final InspectionAnswer? answer;
  final bool enabled;
  final void Function(CheckAnswerState state, {String? numericValue}) onAnswer;

  const _QuestionRow({
    required this.question,
    required this.answer,
    required this.enabled,
    required this.onAnswer,
  });

  @override
  State<_QuestionRow> createState() => _QuestionRowState();
}

class _QuestionRowState extends State<_QuestionRow> {
  final _numCtrl = TextEditingController();

  @override
  void dispose() {
    _numCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final st = widget.answer?.state ?? CheckAnswerState.unanswered;
    final isConditional = q.conditionalOnQuestionId != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isConditional
            ? Colors.orange.withValues(alpha: 0.08)
            : Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: st == CheckAnswerState.failed
              ? Colors.red.withValues(alpha: 0.6)
              : isConditional
                  ? Colors.orange.withValues(alpha: 0.45)
                  : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${q.prompt}${q.required ? " *" : ""}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (q.guidance != null)
                      Text(
                        q.guidance!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (q.type == QuestionType.numericRange)
            Row(
              children: [
                SizedBox(
                  width: 170,
                  child: TextField(
                    controller: _numCtrl,
                    enabled: widget.enabled,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Reading (${q.unit ?? ""})',
                      hintText: '${q.minAcceptable} - ${q.maxAcceptable}',
                    ),
                    onChanged: (val) {
                      final parsed = double.tryParse(val.trim());
                      if (parsed == null) {
                        widget.onAnswer(CheckAnswerState.unanswered,
                            numericValue: val);
                        return;
                      }
                      final ok = (q.minAcceptable == null ||
                              parsed >= q.minAcceptable!) &&
                          (q.maxAcceptable == null ||
                              parsed <= q.maxAcceptable!);
                      widget.onAnswer(
                        ok ? CheckAnswerState.passed : CheckAnswerState.failed,
                        numericValue: val,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                if (st == CheckAnswerState.passed)
                  const StatusPill(label: 'Within Spec', color: Color(0xFF1F8A5B))
                else if (st == CheckAnswerState.failed)
                  const StatusPill(label: 'Out of Range', color: Color(0xFFC62828)),
              ],
            )
          else
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(q.type == QuestionType.yesNo ? 'Yes' : 'Pass'),
                  selected: st == CheckAnswerState.passed,
                  onSelected: widget.enabled
                      ? (_) => widget.onAnswer(CheckAnswerState.passed)
                      : null,
                ),
                ChoiceChip(
                  label: Text(q.type == QuestionType.yesNo ? 'No' : 'Fail'),
                  selected: st == CheckAnswerState.failed,
                  selectedColor: Colors.red.withValues(alpha: 0.25),
                  onSelected: widget.enabled
                      ? (_) => widget.onAnswer(CheckAnswerState.failed)
                      : null,
                ),
                if (!q.required)
                  ChoiceChip(
                    label: const Text('N/A'),
                    selected: st == CheckAnswerState.notApplicable,
                    onSelected: widget.enabled
                        ? (_) => widget.onAnswer(CheckAnswerState.notApplicable)
                        : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
