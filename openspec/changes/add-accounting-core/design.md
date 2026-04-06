## Context

The current repository contains a new Flutter application with no business logic yet. The intended product is a private accounting helper for one food shop owner, focused on quickly entering dish quantities sold and reviewing totals by day, month, and year.

The design must balance two realities:

- The app should feel lightweight and fast because only one owner uses it.
- The cloud data must still be protected correctly because Firebase data protection cannot rely on a hardcoded PIN alone.

The current design conversation has already converged on Firebase as the backend, Cloud Firestore as the primary database, and a future-friendly structure that keeps authentication, catalog management, daily entry, and reporting separate.

## Goals / Non-Goals

**Goals:**
- Define a simple, stable architecture for a single-owner food-shop accounting app.
- Use Firebase Auth plus Firestore rules to protect cloud data while still allowing a convenient local unlock experience.
- Model daily per-item totals directly so quantity entry and summary reports stay easy to reason about.
- Separate core domains so future capabilities can be added without redesigning the data layer.
- Support offline-tolerant data entry and clear future paths for day closing, pricing, export, and historical adjustments.

**Non-Goals:**
- Full restaurant POS workflows such as order tickets, table service, kitchen routing, or payment processing.
- Multi-user collaboration, role-based staff permissions, or customer-facing accounts.
- Detailed event-sourced audit history for every increment/decrement in the initial release.
- Advanced accounting features such as expenses, supplier tracking, tax calculation, or inventory valuation.

## Decisions

### 1. Use Firebase Auth for identity and a local PIN for convenience

The system will use a real Firebase-authenticated owner account as the only cloud identity, while the app may also require a local PIN to unlock the UI quickly on the device.

Rationale:
- Firestore rules can securely restrict data by authenticated owner UID.
- A local PIN alone is not a sufficient trust boundary for cloud data.
- This preserves a convenient owner workflow without weakening backend protection.

Alternatives considered:
- Hardcoded app-only password with open Firestore rules: rejected because it is not secure enough for cloud data.
- Anonymous auth: rejected because it complicates long-term ownership and device migration.

### 2. Use Cloud Firestore instead of Realtime Database or Data Connect

The system will store catalog, daily totals, and reporting source data in Cloud Firestore.

Rationale:
- The data is document-oriented and query patterns are simple but structured.
- Firestore supports offline persistence and predictable querying for day/month/year summaries.
- Firestore rules and FlutterFire support are a good fit for this scale.

Alternatives considered:
- Realtime Database: rejected because Firestore better matches structured querying and future growth.
- Firebase Data Connect: rejected because it adds unnecessary complexity for this stage.

### 3. Model source-of-truth data as daily per-item totals

The system will store one quantity total per active dish per business day rather than persisting every increment or decrement as a primary record.

Rationale:
- Matches the real business requirement: total quantity sold by dish for a given day.
- Simplifies editing, display, and reporting.
- Reduces write volume and avoids unnecessary aggregate recomputation for the MVP.

Alternatives considered:
- Event log as the primary source of truth: rejected for the initial version because it is heavier and adds sync and duplication risk.

### 4. Treat the business date as a first-class concept

Quantity records and reports will be keyed by a chosen business date rather than relying only on wall-clock timestamps.

Rationale:
- Food shops may review or update the same business day across midnight.
- Day, month, and year reports should be based on business reporting periods, not accidental client clock usage.

Alternatives considered:
- Using current device time as the only date basis: rejected because it makes end-of-day correction and late entry harder.

### 5. Keep catalog data separate from daily totals, but snapshot display fields in totals

Menu items will live in their own catalog records. Daily total documents will reference `itemId` and also store display snapshots such as item name and unit.

Rationale:
- Catalog changes remain manageable and future metadata can grow there.
- Historical reports remain readable even if the current menu name or unit changes later.

Alternatives considered:
- Resolve names only by joining current catalog data at read time: rejected because historical display could drift after renames.

### 6. Prefer soft delete/archive for menu items

Menu items will be archived or made inactive instead of being hard-deleted in normal use.

Rationale:
- Historical totals must remain meaningful.
- It avoids orphaned or confusing report data.

Alternatives considered:
- Hard delete: rejected as the default because it is too risky for business history.

### 7. Organize data with owner-scoped paths

The design will use owner-scoped storage paths such as `users/{uid}/menu_items`, `users/{uid}/daily_item_totals`, and `users/{uid}/business_days`.

Rationale:
- Makes single-owner security rules straightforward.
- Leaves a clean path for future multi-user or delegated-account models if ever needed.
- Keeps owner-specific data isolated by construction.

Alternatives considered:
- Flat top-level collections with `ownerUid` in every document: acceptable, but less naturally isolated for this app shape.

## Risks / Trade-offs

- [Risk] Daily totals do not preserve every adjustment event. → Mitigation: keep the source model simple now and leave room for a future adjustment log if needed.
- [Risk] Offline edits from multiple devices could create last-write-wins conflicts. → Mitigation: optimize for one primary owner workflow first and surface sync state clearly when implemented.
- [Risk] Renaming or archiving menu items could confuse reports if historical names are not preserved. → Mitigation: snapshot item name and unit into daily total records.
- [Risk] Business-date rules may be ambiguous around late-night trading. → Mitigation: treat business date selection as an explicit domain concept and capture remaining policy decisions before implementation.
- [Risk] Adding too many future-oriented features now could overcomplicate the MVP. → Mitigation: keep the initial source model limited to owner access, menu catalog, daily totals, and reporting.

## Migration Plan

Because the app has no existing business implementation, migration is primarily initial setup:

1. Connect the Flutter app to the Firebase project.
2. Create the authenticated owner account and define Firestore security rules for that UID.
3. Establish Firestore collections/subcollections for owner profile, menu items, business days, and daily item totals.
4. Build the app flows in this order: access, menu catalog, daily entry, reporting.
5. Seed a small starter catalog and validate report behavior against manual examples.

Rollback approach:
- If a release proves unstable, the app can revert to a prior build with no legacy migration burden because the first rollout defines the baseline schema.
- If the schema needs refinement before launch, the initial Firestore dataset can be reset with low operational risk.

## Open Questions

- Should the initial release support direct numeric entry, plus/minus buttons, or both for daily quantities?
- Does the owner need a formal “close business day” action in the first implementation, or only open editing by date?
- Should reports sort by catalog order, item name, or highest quantity by default?
- Will the owner eventually want price and revenue fields attached to menu items in the near future?
