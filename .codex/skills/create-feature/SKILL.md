---
name: create-feature
description: Generate a complete business feature by coordinating module, entity, DTO, repository, mapper, service, controller, Flyway, search, events, Kafka, and tests under the jordanluis Enterprise Architecture.
---

# Skill: Create Feature

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a complete production-ready feature following the jordanluis Enterprise Architecture.

A feature is a business capability implemented across the correct layers of a module.

This skill coordinates existing skills instead of inventing a separate architecture.

The generated feature must be modular-monolith-first, microservice-ready, DTO-driven, UUID-based, multi-tenant by default, permission-based, and compatible with Spring Boot 3+ and Java 21.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Required skills depend on the feature:

* skills/create-module/skill.md
* skills/create-entity/skill.md
* skills/create-dto/skill.md
* skills/create-repository/skill.md
* skills/create-mapper/skill.md
* skills/create-service/skill.md
* skills/create-controller/skill.md
* skills/create-flyway-migration/skill.md
* skills/create-search-endpoint/skill.md
* skills/create-pagination/skill.md
* skills/create-filter-specification/skill.md
* skills/create-domain-event/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md
* skills/create-unit-test/skill.md
* skills/create-integration-test/skill.md
* skills/create-openapi/skill.md

## Output Location

Feature files are generated under the owning module:

```text
src/main/java/{basePackage}/{module}
```

Database migrations:

```text
src/main/resources/db/migration
```

Tests:

```text
src/test/java/{basePackage}/{module}
```

Module documentation:

```text
src/main/java/{basePackage}/{module}/README.md
```

or:

```text
docs/modules/{module}.md
```

according to existing project conventions.

## Feature Philosophy

A feature must respect module ownership.

Generate only the layers required by the use case, but do not skip required enterprise boundaries.

Controllers expose APIs.

Services execute business logic.

Repositories access persistence.

Mappers isolate DTO mapping.

Events communicate facts.

Migrations own schema changes.

Tests verify behavior.

## Required Input

The agent must ask for or infer:

* Feature name
* Module name
* Entity or aggregate name
* Fields
* Validation rules
* Permissions
* Tenant ownership
* API endpoints
* Search and pagination needs
* Domain events
* Kafka integration needs
* Database migration version
* Test expectations

## Default Assumptions

If the user does not provide details, use:

```text
basePackage = com.jordanluis
tenantAware = true
dtoDriven = true
uuidBased = true
permissionBased = true
softDelete = true
microserviceReady = true
database = PostgreSQL
java = 21
springBoot = 3+
```

## Feature Planning Rules

Before generating code, identify:

```text
Module
Aggregate
Use cases
Endpoints
Permissions
Persistence model
Events
Tests
Migration impact
```

Do not generate code before understanding the owning module boundary.

## Generated Components

Generate the components required by the requested feature.

Common feature output:

```text
Entity
DTOs
Repository
Mapper
Service
ServiceImpl
Controller
Flyway Migration
Permissions
Tests
```

Optional output:

```text
Search endpoint
Pagination
Filter specification
Domain events
Kafka producer
Kafka consumer
OpenAPI annotations
Module README updates
```

## Module Rules

If the module does not exist, use:

```text
skills/create-module/skill.md
```

Generated feature code must remain inside the owning module.

Do not place business logic in common packages.

## Entity Rules

Entities must:

* Extend `BaseEntity`
* Use UUID identifiers
* Use explicit `@Table`
* Use explicit `@Column`
* Include tenant id when tenant-aware
* Use enums for controlled values
* Avoid redefining inherited audit fields

Entity generation must follow:

```text
skills/create-entity/skill.md
```

## DTO Rules

APIs must be DTO-driven.

Generate request and response DTOs as needed:

```text
Create{Entity}Request
Update{Entity}Request
{Entity}Response
{Entity}DetailResponse
{Entity}SearchRequest
```

DTO generation must follow:

```text
skills/create-dto/skill.md
```

Never expose entities.

## Repository Rules

Repositories must:

* Extend `JpaRepository<Entity, UUID>`
* Stay inside the owning module
* Respect soft delete
* Support tenant-aware methods
* Extend `JpaSpecificationExecutor` when dynamic filtering exists

Repository generation must follow:

```text
skills/create-repository/skill.md
```

## Mapper Rules

Generate a mapper when DTO and entity conversion is needed.

Mapper generation must follow:

```text
skills/create-mapper/skill.md
```

Controllers must not perform mapping.

Repositories must not return DTOs.

## Service Rules

Every feature service must have:

```text
Interface
Implementation
```

Services must:

* Contain business logic
* Define transaction boundaries
* Validate persistence-dependent rules
* Validate tenant ownership
* Orchestrate repositories
* Orchestrate mappers
* Publish domain events when required

Service generation must follow:

```text
skills/create-service/skill.md
```

## Controller Rules

Controllers must:

* Use DTOs
* Use path constants
* Use `@PreAuthorize`
* Use permission constants when available
* Delegate to services
* Remain thin

Controller generation must follow:

```text
skills/create-controller/skill.md
```

## Permission Rules

Generate explicit permissions.

Recommended:

```text
{module}.read
{module}.write
{module}.delete
```

Feature-specific permissions may be added when required.

Example:

```text
invoices.approve
payments.refund
reports.export
```

Never authorize using role names.

## Multi-Tenant Rules

Features are tenant-aware by default.

Tenant-owned data must include:

```java
UUID tenantId
```

Services must validate ownership.

Controllers must not parse tenant context.

Repositories must provide tenant-aware queries.

## Flyway Rules

Any schema change must generate a Flyway migration.

Migration generation must follow:

```text
skills/create-flyway-migration/skill.md
```

Use:

* PostgreSQL-compatible SQL
* UUID primary keys
* explicit constraints
* explicit indexes
* tenant-scoped uniqueness
* soft delete columns

## Search Rules

If the feature exposes listing or search:

* Generate pagination
* Generate search DTO
* Generate filter specification for optional filters
* Exclude soft-deleted records
* Apply tenant filtering

Use:

```text
skills/create-search-endpoint/skill.md
skills/create-pagination/skill.md
skills/create-filter-specification/skill.md
```

## Event Rules

Generate domain events when other modules need to react to business facts.

Use:

```text
skills/create-domain-event/skill.md
```

Events must be past tense.

Examples:

```text
UserCreatedEvent
InvoiceApprovedEvent
PaymentProcessedEvent
```

## Kafka Rules

Use Kafka for asynchronous integration or heavy operations.

Use:

```text
skills/create-kafka-producer/skill.md
skills/create-kafka-consumer/skill.md
```

Recommend outbox for critical integration events.

## Testing Rules

Generate tests based on risk and scope.

At minimum:

* Service unit tests for business logic
* Controller tests for permissions and DTO validation
* Repository or integration tests for important queries

Use:

```text
skills/create-unit-test/skill.md
skills/create-integration-test/skill.md
```

## Documentation Rules

Update module README or documentation when the feature adds:

* New endpoints
* New permissions
* New events
* New external integrations
* New database tables
* New operational concerns

## Example Input

```text
Create feature to approve invoices.

Module: billing
Entity: Invoice
Endpoint: POST /invoices/{id}/approve
Permission: invoices.approve
Event: InvoiceApprovedEvent
Kafka: publish invoice approved event
```

## Example Output

```text
ApproveInvoiceRequest
InvoiceResponse
InvoiceService.approve(...)
InvoiceServiceImpl.approve(...)
InvoiceController.approve(...)
InvoiceApprovedEvent
InvoiceApprovedIntegrationEvent
InvoiceApprovedProducer
Flyway permission seed
Service tests
Controller tests
```

## AI Agent Rules

Agents must:

* Analyze existing module structure first
* Reuse existing patterns
* Generate only within the owning module
* Use DTO-driven APIs
* Use UUID identifiers
* Assume tenant awareness by default
* Use permission-based authorization
* Keep controllers thin
* Keep business logic in services
* Generate Flyway migrations for schema changes
* Use PostgreSQL conventions
* Add tests appropriate to feature risk
* Avoid simplifying the architecture
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated features must not:

* Expose entities
* Put business logic in controllers
* Inject repositories into controllers
* Use role-based authorization
* Parse JWT tokens in business code
* Ignore tenant ownership
* Ignore soft delete
* Generate schema changes without Flyway
* Create circular module dependencies
* Place business logic in common packages
* Skip tests for business-critical behavior

## Quality Checklist

Before finishing verify:

* Full target paths are correct
* Existing architecture documents were followed
* Existing skills were reused
* Module ownership is correct
* DTOs are used
* UUID identifiers are used
* Tenant isolation exists
* Permissions are explicit
* Controllers use `@PreAuthorize`
* Controllers remain thin
* Services contain business logic
* Services define transactions
* Repositories stay module-owned
* Mappers isolate mapping
* Flyway migration exists for schema changes
* Search is pageable when needed
* Specifications respect tenant and soft delete
* Events are past-tense business facts
* Kafka uses integration DTOs when needed
* Tests cover important behavior
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

