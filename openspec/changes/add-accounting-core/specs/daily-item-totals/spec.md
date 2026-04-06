## ADDED Requirements

### Requirement: Owner can maintain per-item totals for a selected business day
The system SHALL allow the owner to view and update the total quantity of each active menu item for a selected business day.

#### Scenario: Owner opens a business day with no prior entries
- **WHEN** the owner selects a business day that has no existing totals
- **THEN** the system SHALL show active menu items with an effective quantity of zero

#### Scenario: Owner updates the quantity of an item for the selected day
- **WHEN** the owner increases, decreases, or directly sets the quantity for a menu item on the selected business day
- **THEN** the system SHALL persist the resulting total for that item and business day

### Requirement: Daily quantities cannot fall below zero
The system MUST prevent a recorded daily quantity from being stored as a negative value.

#### Scenario: Owner attempts to decrease quantity below zero
- **WHEN** the owner performs an action that would reduce an item's daily quantity below zero
- **THEN** the system SHALL reject the negative result and keep the quantity at zero or higher

### Requirement: Each item has at most one source-of-truth total per business day
The system MUST maintain a single authoritative total for each menu item within a given business day.

#### Scenario: Owner revisits the same business day and item
- **WHEN** the owner edits a menu item quantity for a business day that already has a stored total
- **THEN** the system SHALL update the existing total instead of creating a second authoritative total for the same item and business day

### Requirement: Daily totals are tied to a business reporting date
The system SHALL record and query item totals by business date so that day, month, and year reporting can use business reporting periods consistently.

#### Scenario: Owner reviews or edits a prior business day
- **WHEN** the owner selects a previous business day
- **THEN** the system SHALL load and edit totals associated with that selected business date rather than the current device time
