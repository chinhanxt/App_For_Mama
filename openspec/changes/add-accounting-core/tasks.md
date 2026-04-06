## 1. Firebase Foundation

- [x] 1.1 Connect the Flutter app to the target Firebase project and generate platform configuration files
- [x] 1.2 Configure Firebase Authentication for the owner account flow
- [x] 1.3 Create initial Firestore structure and security rules for owner-scoped data access
- [x] 1.4 Enable and verify Firestore offline persistence behavior for the app targets

## 2. Access Flow

- [x] 2.1 Implement the startup access flow that distinguishes authenticated and unauthenticated app states
- [x] 2.2 Implement the local app unlock step for returning authenticated owner sessions
- [x] 2.3 Add session handling for sign-in reuse, sign-out, and protected route gating

## 3. Menu Catalog

- [x] 3.1 Implement the menu item data model and repository/service boundaries
- [x] 3.2 Build create, edit, archive, and search flows for menu items
- [x] 3.3 Support stable menu ordering for daily quantity entry screens

## 4. Daily Quantity Entry

- [x] 4.1 Implement business-date selection and derived day/month/year keys
- [x] 4.2 Implement reading active menu items with effective zero quantities for missing daily totals
- [x] 4.3 Implement update flows for increment, decrement, and direct quantity entry with non-negative enforcement
- [x] 4.4 Persist one authoritative daily total per item and business day

## 5. Reporting

- [x] 5.1 Implement day report queries and presentation of per-item totals
- [x] 5.2 Implement month aggregation of daily item totals by menu item
- [x] 5.3 Implement year aggregation of daily item totals by menu item
- [x] 5.4 Preserve historical readability in reports when menu items are renamed or archived

## 6. Validation and Readiness

- [x] 6.1 Add tests for owner-only access behavior and Firestore rule assumptions
- [x] 6.2 Add tests for catalog archive behavior and historical report stability
- [x] 6.3 Add tests for daily total uniqueness, zero-default behavior, and non-negative quantity rules
- [x] 6.4 Validate manual sample data against expected day, month, and year report outputs
