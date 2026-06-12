---
name: review-architecture
description: Review Spring Boot code for jordanluis Enterprise Architecture compliance, prioritizing module boundaries, DTO exposure, tenant isolation, permissions, transactions, migrations, events, Kafka, and tests.
---

# Skill: Review Architecture

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Review Spring Boot code for compliance with the jordanluis Enterprise Architecture.

This skill guides AI agents through enterprise architecture review before accepting generated or modified code.

The review must prioritize architectural risks, security gaps, tenant isolation failures, DTO boundary violations, persistence issues, and production readiness.

## Architecture References

Before reviewing code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-module/skill.md
* skills/create-crud/skill.md
* skills/create-controller/skill.md
* skills/create-service/skill.md
* skills/create-repository/skill.md
* skills/create-security-module/skill.md
* skills/create-flyway-migration/skill.md
* skills/create-search-endpoint/skill.md
* skills/create-domain-event/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md

## Output Location

Architecture review output may be returned as:

```text
Chat response
Pull request review
Inline code comments
docs/reviews/{review-name}.md
```

Only create a review document when requested.

## Review Philosophy

Review for production readiness.

Do not focus on style before correctness.

Prioritize:

* Broken module boundaries
* Tenant isolation gaps
* Permission failures
* Entity exposure
* Transaction problems
* Unsafe database migrations
* Security anti-patterns
* Missing tests for critical behavior
* Code that blocks future microservice extraction

## Review Order

Review in this order:

```text
Architecture boundaries
Security
Multi-tenancy
API contracts
Service layer
Persistence
Transactions
Auditing
Events and Kafka
Migrations
Tests
Operational readiness
```

## Finding Format

Findings must lead the response.

Use severity ordering:

```text
Critical
High
Medium
Low
```

Each finding should include:

* Severity
* File path
* Line number when available
* Problem
* Impact
* Recommendation

Example:

```text
High - UserController.java:42

The controller injects UserRepository directly.

Impact:
Business logic and persistence access bypass the service layer.

Recommendation:
Move repository access into UserServiceImpl and keep the controller delegating to UserService.
```

## Module Boundary Rules

Verify:

* Module owns its controllers
* Module owns its DTOs
* Module owns its services
* Module owns its repositories
* Module owns its entities
* Other modules do not access internal repositories
* Cross-module communication uses service contracts or events
* Common packages do not contain business logic

Flag direct cross-module repository access.

## Controller Review Rules

Controllers must:

* Use `@RestController`
* Use path constants
* Use DTOs
* Use `@PreAuthorize`
* Delegate to services
* Remain thin

Flag controllers that:

* Inject repositories
* Return entities
* Parse JWT tokens
* Read SecurityContext directly
* Validate tenant ownership
* Contain business logic
* Hardcode root paths
* Use role-based authorization

## Service Review Rules

Services must:

* Have interfaces and implementations
* Use `@Service`
* Use constructor injection
* Define transaction boundaries
* Contain business logic
* Validate ownership
* Use repositories only inside the owning module
* Return DTOs or module contracts

Flag services that:

* Expose entities through API contracts
* Parse JWT tokens
* Check permissions with `@PreAuthorize`
* Use `SecurityContextHolder` directly
* Omit transactions for writes
* Perform cross-module repository access
* Duplicate audit timestamp logic

## Repository Review Rules

Repositories must:

* Extend `JpaRepository<Entity, UUID>`
* Stay persistence-focused
* Respect soft delete
* Include tenant-aware queries when needed
* Avoid DTO return types

Flag repositories that:

* Use `Long` or `Integer` identifiers without explicit reason
* Return response DTOs
* Contain business logic
* Contain security logic
* Ignore `deletedAt`
* Ignore tenant id for tenant-owned data

## Entity Review Rules

Entities must:

* Extend `BaseEntity`
* Use UUID identifiers from `BaseEntity`
* Use explicit `@Table`
* Use explicit `@Column`
* Include tenant id when tenant-owned
* Use enums for controlled values
* Avoid redefining inherited audit fields

Flag entities that:

* Redefine `id`
* Redefine audit fields
* Use raw strings for statuses
* Use `double` or `float` for money
* Expose business behavior not appropriate for persistence models

## DTO Review Rules

DTOs must:

* Avoid JPA annotations
* Avoid extending `BaseEntity`
* Use validation annotations for requests
* Avoid exposing entities
* Represent explicit API contracts

Flag APIs that accept or return entities.

## Security Review Rules

Verify:

* Controllers use `@PreAuthorize`
* Authorization uses permissions
* Role names are not hardcoded
* Public endpoints are explicit
* Passwords are hashed
* Sensitive data is not logged
* Current user access uses abstractions
* Current tenant access uses abstractions

Flag:

```java
hasRole("ADMIN")
SecurityContextHolder
repository access in controller
JWT parsing in service
```

unless there is an approved infrastructure reason.

## Multi-Tenant Review Rules

Tenant isolation is mandatory by default.

Verify:

* Tenant-owned entities include `tenantId`
* Repository queries filter by tenant id
* Services validate ownership
* Search specifications include tenant predicates
* Events include tenant id
* Kafka payloads include tenant id
* Controllers do not accept tenant id for ordinary tenant-owned operations

Flag cross-tenant data exposure as high or critical severity.

## Transaction Review Rules

Verify:

* Write operations are transactional
* Read operations use `@Transactional(readOnly = true)`
* Controllers do not define transactions
* Repository methods do not define business transactions
* Event publication respects transaction boundaries
* Kafka critical events use or recommend outbox

## Auditing Review Rules

Verify:

* Entities extend `BaseEntity`
* Audit fields are not duplicated
* `createdAt` and `updatedAt` are not manually repeated in services
* Soft delete sets `deletedAt`
* Soft delete sets `deletedBy` when user context exists
* Audit logs avoid sensitive data
* Correlation ID is used when applicable

## Migration Review Rules

Flyway migrations must:

* Use versioned filenames
* Use PostgreSQL-compatible SQL
* Use lowercase snake_case
* Use UUID primary keys
* Include BaseEntity columns
* Include tenant id when required
* Use explicit constraints
* Use explicit indexes
* Avoid unsafe destructive operations
* Seed permissions when required

Flag schema changes without migrations.

Flag destructive SQL unless explicitly requested and documented.

## Search And Pagination Review Rules

Verify:

* List endpoints are paginated
* Search uses request DTOs
* Search returns response DTOs
* Specifications include soft-delete predicates
* Specifications include tenant predicates
* Sorting is bounded by project conventions
* Frequent filters have indexes

Flag unbounded `findAll` usage on API paths.

## Event Review Rules

Domain events must:

* Be past tense
* Represent business facts
* Include event id
* Include tenant id when required
* Include occurredAt
* Avoid entities
* Avoid sensitive data

Flag command-style event names.

## Kafka Review Rules

Kafka producers and consumers must:

* Use integration event DTOs
* Use topic constants
* Include schema version
* Include tenant id when required
* Avoid JPA entities in payloads
* Use environment-driven configuration
* Consider idempotency for consumers
* Consider outbox for critical producer events

Flag consumers with business logic or direct repository access.

## Test Review Rules

Verify tests cover:

* Service business logic
* Permission behavior
* Validation failures
* Tenant isolation
* Soft delete behavior
* Search filters
* Migration-sensitive repository behavior
* Event publication when required
* Kafka handler idempotency when required

Missing tests should be reported when behavior is important or risky.

## Example Input

```text
Review the billing module architecture.
```

## Example Output

```text
High - billing/controller/InvoiceController.java:38

The controller injects InvoiceRepository directly.

Impact:
This bypasses the service layer and breaks modular monolith boundaries.

Recommendation:
Inject InvoiceService and move repository access to InvoiceServiceImpl.
```

## AI Agent Rules

Agents must:

* Read architecture documents before reviewing
* Inspect existing patterns before judging new code
* Report findings first
* Order findings by severity
* Include file and line references when available
* Focus on risks and regressions
* Avoid large summaries before findings
* Avoid rewriting code unless requested
* Recommend fixes consistent with existing skills
* Treat tenant leaks as high severity or critical
* Treat permission bypasses as high severity or critical
* Use Spring Boot 3+ and Java 21 expectations

## Restrictions

Architecture reviews must not:

* Approve entity exposure through APIs
* Approve controller repository access
* Approve role-based authorization
* Ignore tenant boundaries
* Ignore soft delete
* Ignore missing Flyway migrations
* Ignore missing transaction boundaries
* Recommend microservices before modular monolith boundaries are clean
* Focus only on formatting

## Quality Checklist

Before finishing verify:

* Architecture documents were reviewed
* Existing module patterns were considered
* Findings are listed first
* Findings are ordered by severity
* File paths are included
* Line numbers are included when available
* Security was reviewed
* Multi-tenancy was reviewed
* DTO boundaries were reviewed
* Service boundaries were reviewed
* Repository boundaries were reviewed
* Migrations were reviewed
* Events and Kafka were reviewed when present
* Tests were reviewed
* Recommendations follow repository skills
* No architecture simplification was introduced

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

