import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/state/session_provider.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../assets/presentation/providers/assets_provider.dart';
import '../../domain/document_entity.dart';
import '../providers/documents_provider.dart';

class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key});

  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  DocumentExpiryState? _expiryFilter;

  @override
  Widget build(BuildContext context) {
    final docs = ref.watch(documentsProvider);
    final role = ref.watch(currentRoleProvider);
    final canViewRestricted = RolePermissions.canViewRestrictedDocuments(role);
    final canUpload = RolePermissions.canUploadDocuments(role);

    final filtered = docs.where((d) {
      if (_expiryFilter != null && d.expiryState != _expiryFilter) return false;
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Evidence & Compliance Document Vault',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Role-gated access control (${role.label}) • Expiry alerts for certificates & SLAs',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('Attach Evidence (Mock)'),
                onPressed: canUpload ? () => _showUploadDialog(context) : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('All Documents'),
                selected: _expiryFilter == null,
                onSelected: (_) => setState(() => _expiryFilter = null),
              ),
              for (final st in DocumentExpiryState.values)
                FilterChip(
                  label: Text(st.label),
                  selected: _expiryFilter == st,
                  onSelected: (_) => setState(
                    () => _expiryFilter = _expiryFilter == st ? null : st,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final d = filtered[idx];
                final isRestricted =
                    d.accessPolicy == DocumentAccessPolicy.restrictedAudit &&
                        !canViewRestricted;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        isRestricted
                            ? Icons.lock_outline_rounded
                            : Icons.description_outlined,
                      ),
                    ),
                    title: Text(
                      '${d.title} • ${d.assetTag}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isRestricted
                          ? 'Policy: ${d.accessPolicy.label} — Hidden for ${role.label}. Switch to Clinical Engineer or Auditor to inspect.'
                          : '${d.documentType.label} • ${d.fileName} (${d.fileSizeLabel})\n'
                              'Uploaded ${formatShortDate(d.uploadedAt)} by ${d.uploadedBy}'
                              '${d.expiryDate != null ? " • Expires ${formatShortDate(d.expiryDate!)}" : ""}',
                    ),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        StatusPill(
                          label: d.accessPolicy.label,
                          color: isRestricted ? Colors.red : Colors.blueGrey,
                        ),
                        StatusPill(
                          label: d.expiryState.label,
                          color: docExpiryColor(d.expiryState),
                        ),
                      ],
                    ),
                    onTap: isRestricted
                        ? () => ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Access Denied: ${role.label} cannot open ${d.accessPolicy.label} files.',
                                ),
                              ),
                            )
                        : () => showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(d.title),
                                content: SizedBox(
                                  width: 480,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Asset: ${d.assetTag} • ${d.assetName}'),
                                      Text('File: ${d.fileName} (${d.fileSizeLabel})'),
                                      Text('Type: ${d.documentType.label}'),
                                      Text('Access Policy: ${d.accessPolicy.label}'),
                                      const Divider(height: 20),
                                      Text(d.summary),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Theme.of(ctx)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(Icons.verified_outlined),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Prototype preview: production requires signed short-lived storage URLs & server-side ACL enforcement.',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    final assets = ref.read(assetsProvider).allAssets.take(25).toList();
    String selectedAssetId = assets.first.id;
    DocumentType docType = DocumentType.pmChecklist;
    DocumentAccessPolicy policy = DocumentAccessPolicy.engineeringOnly;
    final titleCtrl = TextEditingController();
    final fileCtrl = TextEditingController(text: 'evidence_upload_2026.pdf');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Attach Evidence Document (Mock)'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedAssetId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Linked Asset'),
                  items: assets
                      .map((a) => DropdownMenuItem(
                            value: a.id,
                            child: Text('${a.assetTag} • ${a.name}'),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setModalState(() => selectedAssetId = v ?? selectedAssetId),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Document Title *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: fileCtrl,
                  decoration: const InputDecoration(labelText: 'File Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<DocumentType>(
                  initialValue: docType,
                  decoration: const InputDecoration(labelText: 'Document Type'),
                  items: DocumentType.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                      .toList(),
                  onChanged: (v) => setModalState(() => docType = v ?? docType),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<DocumentAccessPolicy>(
                  initialValue: policy,
                  decoration: const InputDecoration(labelText: 'Access Policy'),
                  items: DocumentAccessPolicy.values
                      .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                      .toList(),
                  onChanged: (v) => setModalState(() => policy = v ?? policy),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                final asset = assets.firstWhere((a) => a.id == selectedAssetId);
                final role = ref.read(currentRoleProvider);
                final now = DateTime.now();
                ref.read(documentsProvider.notifier).addDocument(
                      EvidenceDocument(
                        id: 'DOC-${707 + ref.read(documentsProvider).length}',
                        assetId: asset.id,
                        assetTag: asset.assetTag,
                        assetName: asset.name,
                        title: titleCtrl.text.trim(),
                        documentType: docType,
                        fileName: fileCtrl.text.trim(),
                        fileSizeLabel: '1.4 MB',
                        uploadedAt: now,
                        uploadedBy: role.actorName,
                        expiryDate: now.add(const Duration(days: 365)),
                        accessPolicy: policy,
                        summary: 'Uploaded via prototype evidence vault.',
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Attach Metadata'),
            ),
          ],
        ),
      ),
    );
  }
}
