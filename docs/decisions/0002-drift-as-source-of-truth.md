# ADR 0002: Drift (SQLite) as the source of truth

- Status: Accepted

## Decision
The UI only reads from the local Drift database. Writes go to SQLite first
and are marked `synced = false`. A sync step pushes them to the remote and
pulls remote changes.

## Alternatives rejected
- **Firestore offline cache**: works, but ties the data model to one vendor
  and gives less control over conflict handling.
- **Remote first, cache second**: the app would feel broken without network.

## Consequences
- Fully usable offline; sync is an optimization, not a requirement.
- Deletes are soft (tombstones) so they can be synced.
