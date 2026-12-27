# ADR 0001: Record architecture decisions

## Status

Proposed

## Context

DisputeIntake contains multiple services and infrastructure
components. Contributors need a consistent way to record
architectural decisions and their rationale.

## Decision

Maintain numbered Architecture Decision Records (ADRs) in
docs/adr using Markdown and the provided ADR template.

Each ADR records its context, decision, status and consequences.
Architecture changes should be reviewed through pull requests.

## Consequences

- Decisions and tradeoffs are traceable in Git.
- Contributors can understand why architectural choices were made.
- Significant changes require documentation maintenance.
- Superseded ADRs remain available for historical context.
