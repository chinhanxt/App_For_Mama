## ADDED Requirements

### Requirement: Primary mobile flows are organized around simple owner tasks
The system SHALL organize the mobile experience around the core owner tasks of unlocking the app, entering daily quantities, viewing reports, and managing menu items.

#### Scenario: Owner navigates after entering the app
- **WHEN** the owner completes the access flow
- **THEN** the system SHALL provide a clear path to the main daily-entry, reporting, and menu-management tasks without requiring deep navigation

### Requirement: Each primary screen emphasizes one main action
The system SHALL structure each primary mobile screen so that one main action is visually dominant and secondary actions are clearly subordinate.

#### Scenario: Owner opens the daily entry screen
- **WHEN** the owner views the daily quantity entry screen
- **THEN** the system SHALL make quantity entry the dominant interaction and keep supporting actions such as date changes or search visually secondary

#### Scenario: Owner opens the report screen
- **WHEN** the owner views a reporting screen
- **THEN** the system SHALL make report selection and summary reading the dominant interaction rather than presenting unrelated controls with equal emphasis

### Requirement: Daily entry uses compact-friendly presentation for repeated input
The system SHALL present the daily quantity workflow in a way that remains friendly while still supporting repeated rapid input on a mobile screen.

#### Scenario: Owner scrolls through many menu items on the selected day
- **WHEN** the owner uses the daily entry list repeatedly
- **THEN** the system SHALL keep item cards or rows compact enough to support efficient scrolling and repeated quantity changes

### Requirement: Menu and reporting screens remain easy for first-time use
The system SHALL present reporting and menu-management information in a way that does not require prior training or complex interpretation.

#### Scenario: Owner opens menu management for the first time
- **WHEN** the owner views the menu-management screen without prior instruction
- **THEN** the system SHALL make create, edit, archive, and search actions easy to recognize

#### Scenario: Owner opens a summary report
- **WHEN** the owner views a day, month, or year report
- **THEN** the system SHALL present totals in a straightforward list or card-based summary that is easy to read on mobile
