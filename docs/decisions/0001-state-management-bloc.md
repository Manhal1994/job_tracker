# ADR 0001: Use Bloc/Cubit for state management

- Status: Accepted
- Date: 2026-11-23

## Context
The app needs predictable, testable state with one-way data flow and no
business logic in widgets. A common choice in German company codebases
is Bloc/Cubit.

## Decision
Use `flutter_bloc` (Cubit for simple screens, Bloc where events matter).
States are immutable (`equatable`, sealed classes).

## Alternatives rejected
- **Riverpod**: excellent and respected, but I want to match what many
  teams in Germany use. Mixing it with Bloc would be inconsistent.
- **setState / ValueNotifier**: does not scale, hard to test.
- **GetX**: hides dependencies, weak testing story.

## Consequences
- Every Cubit gets `bloc_test` tests.
- More boilerplate than Riverpod, accepted for clarity and familiarity.
