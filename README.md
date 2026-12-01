# Hospital Asset Lifecycle Management – Flutter Web Stress Test Prototype

A high-level, interactive Flutter Web prototype blueprint and starter scaffold for validating the most complex UI/architecture areas of a hospital asset lifecycle management system before full implementation.

## Purpose
Stress-test these areas:
- large, searchable/filterable asset register (prototype data; paging pattern represented)
- asset detail and lifecycle timeline
- maintenance work-order status transitions
- dynamic inspection checklist, validation, and completion
- responsive desktop/tablet layout
- document/evidence attachment UI placeholder
- risk/criticality representation
- architecture boundaries and test checklist

## Suggested stack
- Flutter stable
- Riverpod (chosen for prototype; can be replaced with GetX/BLoC)
- `go_router` or Flutter routing of your choice
- Repository boundary for future API integration
- For real production: server-side paging/filtering, authorization, audit trail, offline queue/sync, secure document storage, and API validation belong in the backend and platform architecture.

## Running
1. Install Flutter and enable web: `flutter config --enable-web`
2. Create a Flutter project: `flutter create --platforms web,android,ios hospital_asset_stress_test`
3. Replace `lib/main.dart` with `lib/main.dart` from this folder and add the dependency below.
4. Add to `pubspec.yaml`:
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     flutter_riverpod: ^2.6.1
   ```
5. Run `flutter pub get`
6. Run `flutter run -d chrome`

This starter intentionally uses in-memory demo data and no real authentication, backend, persistence, file upload, or offline sync. It is a prototype to validate UX and state structure, not a production compliance system.

## Folder layout
- `lib/main.dart`: runnable single-file demo UI to reduce setup friction
- `TEST_PLAN.md`: scenario-driven stress test checklist
- `ARCHITECTURE.md`: suggested production architecture and boundaries
- `DATA_MODEL.md`: core entities and fields
- `DECISIONS.md`: technical decision notes
