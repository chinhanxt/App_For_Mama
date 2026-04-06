## ADDED Requirements

### Requirement: Owner can create and maintain menu items
The system SHALL allow the owner to create, edit, and archive menu items used for daily quantity entry and reporting.

#### Scenario: Owner creates a new menu item
- **WHEN** the owner saves a new menu item with a valid name and unit
- **THEN** the system SHALL add the item to the menu catalog for future daily entry

#### Scenario: Owner updates an existing menu item
- **WHEN** the owner edits a menu item and saves the changes
- **THEN** the system SHALL update the catalog record without removing existing historical daily totals

#### Scenario: Owner archives a menu item
- **WHEN** the owner archives an existing menu item
- **THEN** the system SHALL exclude that item from default active entry lists while preserving historical data

### Requirement: Menu items remain searchable and ordered for fast entry
The system SHALL support finding and displaying menu items in a predictable order suitable for repeated daily use.

#### Scenario: Owner searches for a menu item
- **WHEN** the owner enters a search term that matches part of a menu item name
- **THEN** the system SHALL return matching menu items

#### Scenario: Owner views active menu items for normal entry
- **WHEN** the owner opens the daily quantity entry screen
- **THEN** the system SHALL display active menu items in the configured default order

### Requirement: Historical records remain meaningful after catalog changes
The system MUST preserve the meaning of historical daily totals even when catalog items are renamed or archived later.

#### Scenario: Owner renames a menu item after prior sales were recorded
- **WHEN** the owner changes the display name or unit of a menu item that already has historical totals
- **THEN** the system SHALL preserve historical reporting context for previously recorded totals
