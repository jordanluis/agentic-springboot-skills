---
name: create-module-extraction-plan
description: Generate a module extraction plan for moving a modular monolith boundary toward a microservice while preserving DTO APIs, tenant isolation, permissions, data ownership, events, and rollback strategy.
---

# Skill: Create Module Extraction Plan

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready module extraction plans following the jordanluis Enterprise Architecture.

This skill helps teams evaluate and plan the extraction of a modular monolith module into a future microservice without simplifying the architecture or extracting too early.

The default strategy remains:

```text
Modular Monolith First
Microservices Later
```

## Architecture References

Before generating an extraction plan, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/review-architecture/skill.md
* skills/create-module/skill.md
* skills/create-feature/skill.md
* skills/create-domain-event/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md
* skills/create-outbox-pattern/skill.md
* skills/create-architecture-decision-record/skill.md

## Output Location

Generate extraction plans in:

```text
docs/extraction
```

or:

```text
architecture/extraction
```

according to existing repository conventions.

Recommended filename:

```text
{module}-module-extraction-plan.md
```

Example:

```text
docs/extraction/billing-module-extraction-plan.md
```

## Extraction Philosophy

Do not start with microservices.

Extract only when a module has a real reason:

* Independent scaling
* Independent deployment
* Independent team ownership
* Different availability requirements
* Heavy workload isolation
* Integration boundary maturity
* Regulatory or operational need

Extraction is an architectural move, not a default code organization choice.

## Required Sections

Generate:

```text
Purpose
Current Module Boundary
Extraction Drivers
Readiness Assessment
Data Ownership
API Boundary
Security Model
Tenant Isolation
Event Contracts
Database Migration Strategy
Deployment Strategy
Operational Requirements
Migration Phases
Rollback Strategy
Risks
AI Agent Rules
Quality Checklist
Footer
```

## Current Module Boundary Rules

Document what the module owns:

* Controllers
* DTOs
* Services
* Entities
* Repositories
* Mappers
* Events
* Permissions
* Database tables

Also document dependencies on other modules.

## Readiness Assessment Rules

Evaluate:

* Clear business capability
* No direct cross-module repository access
* DTO-driven APIs
* Stable service contracts
* Tenant isolation
* Permission model
* Domain events
* Integration events
* Database ownership
* Test coverage
* Observability

If these are weak, recommend strengthening the modular monolith first.

## Data Ownership Rules

The extracted service must own its data.

Document:

* Tables owned by the module
* Foreign keys crossing module boundaries
* Shared table dependencies
* Required data duplication
* Read models
* Migration sequencing

Avoid shared database ownership after extraction.

## API Boundary Rules

Document external API contracts.

Use DTOs.

Do not expose entities.

Review:

* REST endpoints
* OpenAPI contract
* Error responses
* Pagination
* Search
* Versioning

## Security Rules

The extracted module must continue using:

```text
JWT
Tenant Context
Authorities
Permissions
```

Do not move to role-based authorization.

Document:

* Required permissions
* Token claims
* Public endpoints
* Service-to-service authentication
* Tenant isolation rules

## Tenant Isolation Rules

Extraction must preserve tenant boundaries.

Document:

* Tenant id in tables
* Tenant id in events
* Tenant id in logs
* Tenant id in audit logs
* Cross-tenant access behavior

Tenant leaks are blockers.

## Event Contract Rules

Document events produced and consumed.

For each event:

```text
Name
Topic
Schema version
Producer
Consumer
Tenant id
Aggregate id
Delivery reliability
Outbox required
Idempotency required
```

Events must be business facts.

## Database Migration Strategy

Plan:

* Schema ownership separation
* Data migration
* Foreign key removal or replacement
* Backfill
* Dual-write avoidance
* Cutover
* Rollback

Use Flyway.

Use PostgreSQL-compatible SQL.

Avoid destructive one-step migrations.

## Deployment Strategy

Document:

* Build artifact
* Configuration
* Environment variables
* Database connection
* Kafka topics
* Health checks
* Observability
* Scaling model
* Rollback plan

## Operational Requirements

Document:

* Logs
* Metrics
* Tracing or correlation id
* Alerts
* Dashboards
* Dead-letter topics
* Retry policies
* Backup and restore
* Runbooks

## Migration Phases

Recommended phases:

```text
1. Clean module boundary inside monolith
2. Stabilize DTO and service contracts
3. Introduce events and outbox where needed
4. Separate database ownership
5. Build standalone service shell
6. Mirror traffic or run in shadow mode
7. Cut over consumers
8. Remove old in-monolith paths
```

Adjust phases to project context.

## Rollback Rules

Every extraction plan must include rollback.

Document:

* What can be rolled back
* Data rollback limitations
* Feature flags
* Traffic routing rollback
* Event replay considerations
* Database migration rollback constraints

## Risk Rules

Identify risks:

* Data consistency
* Tenant leakage
* Permission mismatch
* Event duplication
* Event loss
* Latency increase
* Operational complexity
* Incomplete test coverage
* Shared database coupling

## Example Input

```text
Create extraction plan for billing module.
```

## Example Output

```text
docs/extraction/billing-module-extraction-plan.md
```

with:

```text
Current boundary
Readiness assessment
Data ownership
Security model
Tenant isolation
Event contracts
Migration phases
Rollback strategy
Risks
Quality checklist
```

## AI Agent Rules

Agents must:

* Keep modular monolith first
* Recommend extraction only with clear drivers
* Review module boundaries before planning extraction
* Preserve DTO-driven APIs
* Preserve permission-based security
* Preserve multi-tenancy
* Preserve UUID identifiers
* Document data ownership
* Document event contracts
* Recommend outbox for critical events
* Include rollback strategy
* Avoid oversimplified microservice plans
* Use Spring Boot 3+ and Java 21 assumptions

## Restrictions

Generated extraction plans must not:

* Recommend microservices without drivers
* Ignore tenant isolation
* Ignore permission model
* Share repositories across services
* Share entities across services
* Expose JPA entities through APIs
* Skip database ownership analysis
* Skip event idempotency
* Skip rollback strategy
* Ignore operational requirements

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Module boundary is documented
* Extraction drivers are documented
* Readiness assessment exists
* Data ownership is clear
* API boundary is DTO-driven
* Security model is permission-based
* Tenant isolation is preserved
* Event contracts are documented
* Outbox is considered
* Database migration strategy exists
* Deployment strategy exists
* Operational requirements exist
* Migration phases exist
* Rollback strategy exists
* Risks are documented
* Footer exists

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

