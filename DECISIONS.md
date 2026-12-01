# Technical decisions to validate

1. **Flutter Web**: prototype the app-centric administrative UI; benchmark initial load and browser accessibility.
2. **State management**: Riverpod in this prototype. GetX is also viable if the team enforces separation and testability; state management is not inherently required for every local widget interaction.
3. **Repository boundary**: in-memory demo repository now; replace with API-backed repository.
4. **Table**: prototype search/filter UI; production should use server-side pagination, sorting and filtering.
5. **Workflow**: demo transitions are illustrative; backend must enforce legal transitions and audit them.
6. **Offline**: not implemented here. Build a separate spike for queued inspection submissions, conflict resolution and sync.
7. **Evidence**: placeholder only; real files require secure backend storage, access controls, retention and auditability.
8. **ISO alignment**: prototype is not evidence of certification or compliance. Process owners and external specialists must validate workflows and requirements.
