## ADDED Requirements

### Requirement: Owner can unlock the app through an owner-only access flow
The system SHALL restrict access to the business application to the owner account and SHALL require an app unlock step before protected business screens are shown.

#### Scenario: Owner opens the app with a valid authenticated session
- **WHEN** the owner launches the app and the Firebase session is still valid
- **THEN** the system SHALL require the configured app unlock step before showing protected business screens

#### Scenario: Owner opens the app without a valid authenticated session
- **WHEN** the owner launches the app and no valid Firebase-authenticated owner session exists
- **THEN** the system SHALL require owner authentication before protected business data can be read or written

### Requirement: Cloud data access is limited to the authenticated owner
The system MUST restrict cloud data reads and writes so that only the authenticated owner identity can access business records.

#### Scenario: Authenticated owner accesses business data
- **WHEN** the authenticated owner requests catalog, daily totals, or reports
- **THEN** the system SHALL allow access to the owner-scoped records

#### Scenario: Non-owner or unauthenticated access is attempted
- **WHEN** a user without the authorized owner identity attempts to read or write business records
- **THEN** the system MUST deny the request

### Requirement: The access flow preserves owner convenience on a private device
The system SHALL support a persistent authenticated session so the owner does not need to complete full cloud sign-in for every app launch on the same device.

#### Scenario: Owner returns to the app on the same device
- **WHEN** the owner has previously authenticated successfully and the cloud session remains valid
- **THEN** the system SHALL reuse that authenticated session and only require the local app unlock step
