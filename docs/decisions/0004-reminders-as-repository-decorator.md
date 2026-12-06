# ADR 0004: Reminders via a repository decorator

- Status: Accepted

## Decision
`ReminderApplicationRepository` wraps the real repository and schedules or
cancels notifications after successful saves and deletes.

## Alternatives rejected
- **Scheduling inside the Cubit**: mixes platform concerns into state logic.
- **Scheduling inside the Drift repository**: couples storage to notifications.

## Consequences
- Cubit and database stay unaware of notifications; easy to test with mocks.
- Records pulled from the remote do not schedule reminders yet.
