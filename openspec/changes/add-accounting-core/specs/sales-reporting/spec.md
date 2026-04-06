## ADDED Requirements

### Requirement: Owner can view item summaries for a single business day
The system SHALL provide a day report that lists each recorded menu item and its total quantity for the selected business day.

#### Scenario: Owner opens a day report with recorded totals
- **WHEN** the owner requests a report for a business day that has stored item totals
- **THEN** the system SHALL display each recorded item with its total quantity for that day

### Requirement: Owner can view aggregated item summaries for a month
The system SHALL provide a month report that aggregates recorded daily item totals for the selected business month.

#### Scenario: Owner opens a month report
- **WHEN** the owner requests a report for a selected month
- **THEN** the system SHALL aggregate daily item totals in that month and display the summed quantity for each item

### Requirement: Owner can view aggregated item summaries for a year
The system SHALL provide a year report that aggregates recorded daily item totals for the selected business year.

#### Scenario: Owner opens a year report
- **WHEN** the owner requests a report for a selected year
- **THEN** the system SHALL aggregate daily item totals in that year and display the summed quantity for each item

### Requirement: Reports remain readable after catalog changes
The system MUST preserve readable report output even if menu items have later been renamed or archived.

#### Scenario: Owner views historical reports after changing the menu catalog
- **WHEN** the owner opens a report covering dates that include items later renamed or archived
- **THEN** the system SHALL still display meaningful item names and quantities for those historical totals
