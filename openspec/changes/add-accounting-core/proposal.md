## Why

The app is moving from a blank Flutter starter into a single-owner business tool for recording dish quantities and reviewing simple sales summaries for a food shop. A clear functional specification is needed now so the initial Firebase-backed architecture stays simple, secure, and easy to extend without reworking core data flows later.

## What Changes

- Define owner-only access requirements using a local app unlock flow backed by a real Firebase identity for data protection.
- Define menu catalog management requirements for creating, editing, archiving, and searching dishes.
- Define daily quantity recording requirements centered on per-item totals for a selected business day instead of per-click event logging.
- Define day, month, and year reporting requirements that aggregate item totals into readable summaries.
- Establish foundational data and workflow expectations so later additions such as price tracking, day closing, shift summaries, and audit logs can be added without redesigning the core model.

## Capabilities

### New Capabilities
- `owner-access`: Owner-only authentication and app unlock behavior for a single-user accounting workflow.
- `menu-catalog`: Dish catalog management including create, update, archive, ordering, and search behavior.
- `daily-item-totals`: Daily business-date quantity entry and maintenance for each active dish.
- `sales-reporting`: Aggregated reporting for day, month, and year views based on recorded item totals.

### Modified Capabilities

None.

## Impact

- Affects Flutter app structure, navigation, and state management boundaries.
- Introduces Firebase Auth, Cloud Firestore, Firestore security rules, and offline-aware sync expectations.
- Establishes the core Firestore collections/subcollections and reporting query patterns that future features will depend on.
