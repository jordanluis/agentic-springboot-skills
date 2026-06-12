---
name: create-architecture-decision-record
description: Generate Architecture Decision Records documenting enterprise architecture decisions, alternatives, consequences, implementation guidance, and AI agent rules for the jordanluis Enterprise Architecture.
---

# Skill: Create Architecture Decision Record

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Architecture Decision Records following the jordanluis Enterprise Architecture.

Architecture Decision Records document important technical and architectural decisions so teams and AI coding agents understand why the system is designed a certain way.

ADRs preserve context.

They prevent repeated debates.

They guide future implementation.

## Architecture References

Before generating an ADR, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/review-architecture/skill.md
* skills/create-module/skill.md
* skills/create-feature/skill.md
* skills/create-module-extraction-plan/skill.md

## Output Location

Generate ADRs in:

```text
docs/adr
```

or:

```text
architecture/adr
```

according to existing repository conventions.

Recommended filename:

```text
ADR-{number}-{decision-title}.md
```

Example:

```text
ADR-0001-modular-monolith-first.md
ADR-0002-permission-based-authorization.md
ADR-0003-outbox-for-critical-events.md
```

## ADR Philosophy

An ADR documents one decision.

It should be clear enough for:

* Backend engineers
* Enterprise architects
* Security reviewers
* DevOps engineers
* AI coding agents
* Future maintainers

ADRs must be practical.

They must not become vague essays.

## ADR Status Rules

Use one status:

```text
Proposed
Accepted
Deprecated
Superseded
```

Accepted decisions guide implementation.

Superseded decisions must link to the newer ADR.

## Required Sections

Generate:

```text
Title
Status
Date
Context
Decision
Consequences
Architecture Principles
Implementation Guidance
AI Agent Rules
Quality Checklist
Footer
```

## Title Rules

Use clear decision titles.

Good:

```text
ADR-0003: Use Outbox Pattern for Critical Kafka Events
```

Avoid:

```text
ADR-0003: Kafka
```

## Context Rules

Context explains the problem.

Include:

* Current architecture
* Business pressure
* Technical constraints
* Security requirements
* Tenant requirements
* Operational requirements
* Alternatives considered

## Decision Rules

Decision must be explicit.

Example:

```text
We will use the outbox pattern for critical Kafka integration events.
```

Avoid ambiguous phrasing.

## Consequences Rules

Document positive and negative consequences.

Examples:

Positive:

```text
Events are not lost when Kafka is temporarily unavailable.
```

Negative:

```text
The system requires an outbox publisher and retry monitoring.
```

## Alternatives Rules

Document reasonable alternatives.

Examples:

```text
Direct Kafka publish from service
Transactional outbox
Best-effort domain event listener
CDC-based publishing
```

Explain why the chosen option fits the architecture.

## Architecture Principles Rules

Tie the ADR to principles.

Examples:

```text
Modular Monolith First
Microservice Ready
DTO Driven APIs
UUID Based Domain Model
Multi-Tenant by Default
Permission Based Security
AOP for Cross-Cutting Concerns
Flyway for Database Migrations
PostgreSQL
Spring Boot 3+
Java 21
```

## Implementation Guidance Rules

Include implementation guidance for agents and engineers.

Example:

```text
Generated Kafka producers for critical events must write an outbox record inside the same transaction as the aggregate change.
```

Guidance should reference existing skills when useful.

## AI Agent Rules

Every ADR must include AI agent rules.

Example:

```text
AI agents must not publish critical Kafka events directly from services without outbox support.
```

AI agent rules should be concrete and enforceable.

## Numbering Rules

Use the next available ADR number.

Format:

```text
ADR-0001
ADR-0002
ADR-0003
```

Before creating a new ADR, inspect existing ADR files.

Do not reuse numbers.

## Date Rules

Use ISO date format.

Example:

```text
2026-06-12
```

## Superseding Rules

If an ADR replaces another ADR, include:

```text
Supersedes: ADR-0002
```

If an ADR is replaced, update the old ADR status to:

```text
Superseded
```

only when explicitly requested.

## Example Input

```text
Create ADR for using outbox pattern for critical Kafka events.
```

## Example Output

```text
architecture/adr/ADR-0003-use-outbox-pattern-for-critical-kafka-events.md
```

with:

```text
Status
Date
Context
Decision
Consequences
Alternatives
Implementation Guidance
AI Agent Rules
Quality Checklist
```

## ADR Template

```md
# ADR-0001: Decision Title

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Status

Accepted

## Date

2026-06-12

## Context

Describe the problem and constraints.

## Decision

Describe the decision.

## Alternatives Considered

Describe alternatives.

## Consequences

Describe positive and negative consequences.

## Architecture Principles

List relevant principles.

## Implementation Guidance

Describe how code should follow this decision.

## AI Agent Rules

List concrete rules.

## Quality Checklist

List verification items.
```

## AI Agent Rules

Agents must:

* Create one ADR per decision
* Inspect existing ADR numbers first
* Use clear titles
* Use explicit status
* Use ISO dates
* Document context
* Document decision
* Document alternatives
* Document consequences
* Connect to architecture principles
* Provide implementation guidance
* Include AI agent rules
* Include the jordanluis footer

## Restrictions

Generated ADRs must not:

* Combine unrelated decisions
* Use vague titles
* Skip alternatives
* Skip consequences
* Reuse ADR numbers
* Contradict architecture documents without explaining supersession
* Recommend microservices before modular boundaries are clean
* Omit tenant and security impact when relevant

## Quality Checklist

Before finishing verify:

* Full target path is correct
* ADR number is unique
* Status exists
* Date uses ISO format
* Context exists
* Decision is explicit
* Alternatives are documented
* Consequences are documented
* Architecture principles are referenced
* Implementation guidance exists
* AI agent rules exist
* Footer exists
* ADR is clear for future maintainers

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

