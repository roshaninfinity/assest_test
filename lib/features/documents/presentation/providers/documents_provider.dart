import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_seed.dart';
import '../../../../core/state/session_provider.dart';
import '../../domain/document_entity.dart';

class DocumentsNotifier extends StateNotifier<List<EvidenceDocument>> {
  final Ref _ref;
  DocumentsNotifier(this._ref) : super(DemoSeed.buildDocuments());

  void addDocument(EvidenceDocument doc) {
    final role = _ref.read(currentRoleProvider);
    state = [doc, ...state];
    _ref.read(auditLogProvider.notifier).record(
          actor: role.actorName,
          roleLabel: role.label,
          action: 'Uploaded Document',
          entityType: 'Document',
          entityId: doc.id,
          details: '${doc.title} (${doc.fileName}) attached to ${doc.assetTag}.',
        );
  }

  void resetToSeed() => state = DemoSeed.buildDocuments();
}

final documentsProvider =
    StateNotifierProvider<DocumentsNotifier, List<EvidenceDocument>>(
  (ref) => DocumentsNotifier(ref),
);
