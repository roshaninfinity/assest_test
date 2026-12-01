# Stress test plan

## A. Asset register
- [ ] Load 1,000–10,000 simulated assets without UI freezing (increase dataset externally for performance tests).
- [ ] Search by asset ID, name, serial, department, location, category.
- [ ] Combine category, status, risk, and department filters.
- [ ] Clear filters and preserve intended sort.
- [ ] Check empty state, loading state, error state, and retry.
- [ ] Check table responsiveness at 1280px, 1024px, 768px, and narrow mobile widths.
- [ ] Test bulk selection and bulk actions design before implementing them.
- [ ] Confirm backend pagination is planned; do not rely on loading the full production dataset in browser memory.

## B. Asset detail / lifecycle
- [ ] Open an asset and inspect summary, location, custodian, status, risk, and maintenance history.
- [ ] Lifecycle timeline displays acquisition, commissioning, service, transfer, and retirement events.
- [ ] Missing fields and long names don't overflow.
- [ ] Evidence/certificate placeholders show filename, type, expiry date and access state.

## C. Work order
- [ ] Change status: Reported → Assigned → In Progress → Completed → Verified → Closed.
- [ ] Prevent invalid transitions in production API, not just UI.
- [ ] Capture priority, assignee, due date, problem description and resolution.
- [ ] Verify audit history records who/what/when in production.
- [ ] Check overdue and critical equipment scenarios.

## D. Inspection checklist
- [ ] Required questions cannot be skipped.
- [ ] Failed check triggers an issue/repair follow-up path.
- [ ] Notes and attachments are represented.
- [ ] Check conditional questions.
- [ ] Validate progress and completion state.
- [ ] Test keyboard-only navigation and screen-reader labels.
- [ ] Test loss of connectivity and sync conflicts in a separate offline prototype.

## E. Security & permissions
- [ ] Role-based screen visibility.
- [ ] API enforces authorization independently of frontend.
- [ ] Session expiry and reauthentication.
- [ ] Sensitive documents are not publicly accessible.
- [ ] Audit trail cannot be edited by ordinary users.

## F. Performance / reliability
- [ ] Profile production build, not only debug.
- [ ] Test slow network, API timeout, retry and duplicate submission.
- [ ] Avoid rebuilding the entire page for small state changes.
- [ ] Lazy-load heavy details and document previews.
- [ ] Check chart/table performance with realistic data.
- [ ] Test target browsers (Chrome, Edge, Safari) as required.

## G. Acceptance
- [ ] No layout overflow at supported widths.
- [ ] Empty/loading/error/success states are implemented.
- [ ] Data validation is understandable.
- [ ] All workflow transitions have explicit rules.
- [ ] API, persistence, audit, permissions and offline behavior are not simulated as production-ready.
