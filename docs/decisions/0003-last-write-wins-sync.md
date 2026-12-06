# ADR 0003: Last-write-wins conflict resolution

- Status: Accepted

## Decision
Every row has `updatedAt`. On pull, a remote record replaces the local one
only if its `updatedAt` is newer. Sync runs on start, after each local write,
and when connectivity returns.

## Alternatives rejected
- **Field-level merge / CRDTs**: too complex for a single-user app.
- **Server timestamps**: needs server logic; client clocks are acceptable
  for one user across a few devices.

## Consequences
- Simple and predictable. Edits from two devices at nearly the same time
  can lose the older edit; accepted for this scope.
- Client clock skew can cause wrong winners. Revisit if multi-user.
