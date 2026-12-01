# Architecture recommendation

Prototype uses a simple feature-oriented structure with Riverpod state, but keep the framework choice replaceable.

## Production structure
```text
lib/
  app/
    router/
    theme/
    shell/
  core/
    api/
    auth/
    permissions/
    error/
    widgets/
    offline/
    audit/
  features/
    assets/
      data/ (datasources, repositories, DTOs)
      domain/ (entities, rules)
      presentation/ (pages, widgets, providers)
    work_orders/
    inspections/
    calibration/
    risk/
    inventory/
    documents/
    lifecycle/
    reporting/
```

## Boundaries
- Widgets: render state and dispatch user intent.
- Providers/notifiers: coordinate presentation state.
- Domain rules: lifecycle/work-order transition rules and validation.
- Repository: abstract API and persistence.
- Backend: authorization, validation, workflow enforcement, audit records, business rules, and secure document access.

## State categories
- Local ephemeral UI: `setState` (tab, dialog, temporary selection).
- Shared app state: provider/notifier (current facility, session, preferences).
- Server state: repository-backed async state, paging and cache policy.
- Form state: reusable validation and checklist draft state.

## Production cautions
Flutter Web is suitable for interactive, app-centric dashboards. Test browser accessibility, keyboard/focus behavior, large data sets, browser/device APIs, initial load and target browser support early. Offline workflows require local storage, queued writes, conflict handling, and explicit sync states.
