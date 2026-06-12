# AGENTS.md

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Guide Codex, GPT, and other AI coding agents working in this repository.

Agents must follow the jordanluis Enterprise Architecture and use the native Codex skills under `.codex/skills/` before generating or reviewing Spring Boot code.

## Architecture References

Read these documents before generating enterprise code:

* `architecture/ARCHITECTURE.md`
* `architecture/MODULES.md`
* `architecture/SECURITY.md`
* `architecture/AUDITING.md`

## jordanluis Enterprise Architecture

The default architecture is a modular monolith with clear business-module boundaries and future microservice extraction readiness.

Agents must apply these principles:

* Modular Monolith First
* Microservice Ready
* DTO Driven APIs
* UUID Based Domain Model
* Multi-Tenant by Default
* Permission Based Security
* Dynamic Roles
* AOP for Cross-Cutting Concerns
* Flyway for Database Migrations
* PostgreSQL
* Spring Boot 3+
* Java 21
* Agent-Friendly Development

## Spring Boot Standards

* Use Spring Boot 3+ conventions.
* Use Java 21 language and library conventions.
* Use `jakarta.*` packages, not legacy `javax.*`.
* Keep controllers thin.
* Put business logic in services.
* Use service interfaces and service implementations.
* Use constructor injection only.
* Use `@Transactional` in service implementations.
* Use `@Transactional(readOnly = true)` for read operations.

## PostgreSQL And Flyway Standards

* Use PostgreSQL-compatible SQL.
* Use Flyway versioned migrations under `src/main/resources/db/migration`.
* Use lowercase table names and snake_case column names.
* Use UUID primary keys.
* Use explicit foreign key names, unique constraint names, and index names.
* Add indexes for tenant IDs, foreign keys, soft delete columns, status columns, and frequently searched fields.
* Avoid destructive migrations unless explicitly requested and documented.

## DTO Standards

* Controllers must receive and return DTOs.
* Never expose JPA entities through REST APIs.
* Use request DTOs for client input.
* Use response DTOs for API output.
* Use validation annotations on request DTOs.
* Keep mapping logic outside controllers.

## UUID Domain Model Standards

* Entities must use UUID identifiers by default.
* Repositories must use `JpaRepository<Entity, UUID>`.
* Do not use numeric IDs unless explicitly required.
* Entity audit fields should come from `BaseEntity`.

## Multi-Tenant Standards

* Assume tenant awareness by default.
* Tenant-owned entities must include `tenantId`.
* Services validate tenant ownership.
* Controllers must not parse tenant context.
* Repositories must provide tenant-aware queries.
* Search specifications must include tenant predicates.
* Domain events and Kafka events must include tenant ID when tenant-owned.

## Permission-Based Security Standards

* Authorization must be permission-based.
* Controllers enforce permissions with `@PreAuthorize`.
* Use `hasAuthority`, not `hasRole`.
* Role names are dynamic tenant configuration.
* Permissions are stable technical capabilities.
* Services must not parse JWT tokens.
* Services must not read `SecurityContextHolder` directly.
* Use `CurrentUserProvider` and `CurrentTenantProvider` abstractions.

## Available Native Codex Skills

* `create-aop-auditing` - Generate centralized Spring AOP auditing infrastructure for createdBy, updatedBy, deletedBy, soft delete metadata, and tenant-aware audit behavior following the jordanluis Enterprise Architecture.
* `create-aop-logging` - Generate centralized Spring AOP logging infrastructure with execution timing, exception logging, correlation ID awareness, and sensitive-data protection following the jordanluis Enterprise Architecture.
* `create-api-response` - Generate consistent API response wrappers such as ApiResponse, PageResponse, ErrorResponse, and response factories for DTO-driven Spring Boot APIs following the jordanluis Enterprise Architecture.
* `create-architecture-decision-record` - Generate Architecture Decision Records documenting enterprise architecture decisions, alternatives, consequences, implementation guidance, and AI agent rules for the jordanluis Enterprise Architecture.
* `create-audit-log` - Generate append-only audit log infrastructure with tenant, actor, resource, correlation, metadata, Flyway migration, and safe logging guidance following the jordanluis Enterprise Architecture.
* `create-controller` - Generate production-ready REST controllers with DTO-driven APIs, ApplicationConfig paths, @PreAuthorize permissions, validation, and thin-controller boundaries following the jordanluis Enterprise Architecture.
* `create-correlation-id` - Generate correlation ID infrastructure for HTTP filters, response headers, logs, error responses, audit logs, Kafka propagation, and external calls following the jordanluis Enterprise Architecture.
* `create-crud` - Generate complete CRUD implementations including entity, DTOs, repository, mapper, service, controller, validation, permissions, soft delete, and tenant awareness following the jordanluis Enterprise Architecture.
* `create-current-tenant-provider` - Generate CurrentTenantProvider infrastructure for centralized UUID tenant resolution, tenant-aware services, specifications, repositories, and Kafka handlers following the jordanluis Enterprise Architecture.
* `create-current-user-provider` - Generate CurrentUserProvider infrastructure for authenticated UUID user access in services, auditing, events, and tests without leaking Spring Security or JWT parsing into business code.
* `create-docker-support` - Generate Docker and container support for Spring Boot applications following the jordanluis Enterprise Architecture.
* `create-domain-event` - Generate domain events as past-tense business facts with UUID event IDs, tenant context, actor context, timestamps, transaction guidance, and microservice-ready contracts.
* `create-dto` - Generate request, response, detail, summary, and search DTOs with validation annotations and no JPA/entity leakage following the jordanluis Enterprise Architecture.
* `create-entity` - Generate a JPA entity following the jordanluis Enterprise Architecture with UUID identity, BaseEntity inheritance, explicit columns, tenant awareness, soft delete compatibility, and Java 21 conventions.
* `create-exception` - Generate centralized exception handling classes, ErrorResponse, GlobalExceptionHandler, and REST-friendly business, validation, security, and tenant exception mappings.
* `create-feature` - Generate a complete business feature by coordinating module, entity, DTO, repository, mapper, service, controller, Flyway, search, events, Kafka, and tests under the jordanluis Enterprise Architecture.
* `create-filter-specification` - Generate Spring Data JPA filter specifications for dynamic search with optional predicates, tenant filtering, soft-delete filtering, Pageable support, and DTO-driven request filters.
* `create-flyway-migration` - Generate PostgreSQL Flyway migrations with UUID primary keys, BaseEntity columns, tenant_id, explicit constraints, indexes, soft delete support, and production-safe schema changes.
* `create-github-actions` - Generate GitHub Actions CI/CD workflows for Spring Boot projects following the jordanluis Enterprise Architecture.
* `create-global-exception-handler` - Generate a production-ready @RestControllerAdvice GlobalExceptionHandler with consistent ErrorResponse mapping for validation, business, security, tenant, not-found, and unexpected errors.
* `create-integration-test` - Generate Spring Boot integration tests using MockMvc, Testcontainers, PostgreSQL, security checks, tenant isolation, soft delete, validation, and real application flows.
* `create-kafka-consumer` - Generate Kafka consumers with thin listener classes, integration event DTOs, service delegation, tenant context, idempotency, retry, dead-letter, and safe logging guidance.
* `create-kafka-producer` - Generate Kafka producers with integration event DTOs, topic constants, schema versioning, tenant context, stable keys, transaction guidance, and outbox recommendations.
* `create-mapper` - Generate entity-to-DTO mapper classes that isolate mapping logic from controllers, services, and repositories following the jordanluis Enterprise Architecture.
* `create-module` - Generate a Spring Boot business module structure with config, constants, controllers, DTOs, entities, mappers, repositories, services, validators, permissions, and microservice-ready boundaries.
* `create-module-extraction-plan` - Generate a module extraction plan for moving a modular monolith boundary toward a microservice while preserving DTO APIs, tenant isolation, permissions, data ownership, events, and rollback strategy.
* `create-module-readme` - Generate module README documentation describing purpose, responsibilities, endpoints, permissions, package structure, tenant behavior, and microservice readiness.
* `create-openapi` - Generate OpenAPI documentation with springdoc, @Tag, @Operation, @Schema, JWT security scheme, permission notes, error responses, pagination, and DTO-only schemas.
* `create-openapi-contract-review` - Review OpenAPI contracts for DTO boundaries, documented permissions, tenant behavior, error response consistency, pagination, search filters, versioning, and sensitive-data exposure.
* `create-outbox-pattern` - Generate transactional outbox pattern infrastructure for reliable Kafka integration events with PostgreSQL jsonb payloads, retries, status tracking, Flyway migration, and tenant-aware publishing.
* `create-pagination` - Generate pagination support with PageResponse, Pageable endpoints, DTO mapping, tenant-aware repository queries, sorting, bounded page sizes, and soft-delete filtering.
* `create-permission` - Generate stable permission constants, permission seed migrations, controller @PreAuthorize usage, and tenant-aware dynamic role integration following the jordanluis Enterprise Architecture.
* `create-repository` - Generate Spring Data JPA repositories using JpaRepository<Entity, UUID>, soft-delete-aware methods, tenant-aware queries, derived queries, and clean module-private persistence boundaries.
* `create-role-management` - Generate tenant-aware dynamic role management with Role, Permission, RolePermission, UserRole, DTOs, services, controllers, Flyway migrations, and permission-based authorization.
* `create-search-endpoint` - Generate DTO-driven search endpoints with SearchRequest DTOs, Pageable, PageResponse, specifications, tenant isolation, soft-delete filtering, sorting, and read permissions.
* `create-security-module` - Generate a multi-tenant Spring Security 6 module with JWT authentication, stable permissions, dynamic roles, tenant context, current user providers, login, refresh, and permission-based authorization.
* `create-service` - Generate service interfaces and implementations with business logic, transaction boundaries, validation, repository orchestration, DTO mapping, tenant ownership, and no security/JWT leakage.
* `create-tenant-context` - Generate tenant context infrastructure with ThreadLocal context, CurrentTenantProvider, filters, Kafka tenant execution helpers, cleanup rules, and centralized tenant resolution.
* `create-test-data-builder` - Generate test data builders for entities, DTOs, events, and security fixtures with valid defaults, UUID identifiers, tenant support, deterministic time, and dependency-free test setup.
* `create-unit-test` - Generate fast JUnit 5, Mockito, and AssertJ unit tests for service business logic, validation failures, not-found paths, ownership checks, soft delete, and no infrastructure dependencies.
* `create-validation` - Generate layered validation with Jakarta DTO annotations, @Valid controllers, service business validation, reusable validators, tenant-scoped uniqueness, database constraints, and explicit exceptions.
* `review-architecture` - Review Spring Boot code for jordanluis Enterprise Architecture compliance, prioritizing module boundaries, DTO exposure, tenant isolation, permissions, transactions, migrations, events, Kafka, and tests.

## Agent Rules

* Read the relevant architecture documents before generating code.
* Use the relevant native Codex skill from `.codex/skills/` before implementing or reviewing work.
* Preserve the original `skills/` folder. It is the source skill collection.
* Generate new Codex-native skills under `.codex/skills/`.
* Do not simplify the architecture.
* Keep generated output production-ready.
* Keep modules microservice-ready without prematurely forcing microservices.
* Include the jordanluis footer in generated architecture artifacts when the target file convention requires it.

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)
