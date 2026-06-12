---
name: create-current-tenant-provider
description: Generate CurrentTenantProvider infrastructure for centralized UUID tenant resolution, tenant-aware services, specifications, repositories, and Kafka handlers following the jordanluis Enterprise Architecture.
---

# Skill: Create Current Tenant Provider

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready current tenant provider infrastructure following the jordanluis Enterprise Architecture.

CurrentTenantProvider exposes tenant identity through an abstraction so services, repositories, auditing, search, and Kafka handlers can enforce tenant isolation without parsing JWT tokens or HTTP headers.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-tenant-context/skill.md
* skills/create-security-module/skill.md
* skills/create-service/skill.md
* skills/create-filter-specification/skill.md
* skills/create-kafka-consumer/skill.md

## Output Location

Provider interface:

```text
src/main/java/{basePackage}/common/security/CurrentTenantProvider.java
```

Provider implementation:

```text
src/main/java/{basePackage}/common/security/impl/SecurityCurrentTenantProvider.java
```

Optional tenant context:

```text
src/main/java/{basePackage}/common/tenant/TenantContext.java
```

Optional test provider:

```text
src/test/java/{basePackage}/common/security/TestCurrentTenantProvider.java
```

## Provider Philosophy

Tenant identity is a first-class architectural concern.

Every tenant-owned operation must know:

```text
current tenant id
```

Services should depend on:

```java
CurrentTenantProvider
```

not security framework internals.

## Interface Rules

Generate:

```java
public interface CurrentTenantProvider {

    UUID getCurrentTenantId();

    boolean hasTenant();
}
```

Keep the interface small.

Avoid adding business tenant lookups.

## Implementation Rules

Generate:

```java
@Component
public class SecurityCurrentTenantProvider
        implements CurrentTenantProvider {
}
```

Implementation may read from:

```text
TenantContext
SecurityContext
AuthenticatedUser
```

depending on existing project conventions.

## Service Usage Rules

Services must inject:

```java
private final CurrentTenantProvider currentTenantProvider;
```

Use:

```java
UUID tenantId =
    currentTenantProvider.getCurrentTenantId();
```

Then call tenant-aware repository methods.

Example:

```java
userRepository.findByIdAndTenantIdAndDeletedAtIsNull(
    id,
    tenantId
);
```

## Ownership Rules

Ownership validation belongs in services.

Example:

```java
if (!entity.getTenantId().equals(tenantId)) {
    throw new TenantAccessDeniedException();
}
```

Controllers must not validate ownership.

## Repository Rules

Repositories receive tenant id explicitly.

Good:

```java
findAllByTenantIdAndDeletedAtIsNull(
    tenantId,
    pageable
)
```

Avoid:

```text
hidden tenant magic
```

unless the project has an approved global filter strategy.

## Specification Rules

Search specifications must include tenant predicates.

Example:

```java
Specification.where(notDeleted())
        .and(belongsToTenant(tenantId));
```

Service passes the tenant id into the specification.

## Controller Rules

Controllers must not:

* Parse JWT
* Read tenant headers directly
* Accept tenant id for ordinary tenant-owned operations
* Perform ownership validation

Platform administration endpoints are the exception and must be explicit.

## Kafka Rules

Kafka consumers must set tenant context from the event payload or headers before invoking tenant-aware services.

Event payloads must include:

```java
UUID tenantId
```

when tenant-owned.

Always clear tenant context after message processing.

## Exception Rules

When tenant is required but unavailable, throw:

```java
TenantAccessDeniedException
```

or:

```java
UnauthorizedException
```

according to project conventions.

Do not silently continue with a missing tenant for tenant-owned data.

## Multi-Tenant Rules

Tenant id must be:

* UUID-based
* Resolved centrally
* Passed explicitly to repositories
* Included in tenant-owned events
* Included in audit logs when applicable
* Excluded from ordinary request DTOs unless required

## Testing Rules

Unit tests should mock:

```java
CurrentTenantProvider
```

Example:

```java
when(
    currentTenantProvider.getCurrentTenantId()
).thenReturn(tenantId);
```

Test:

* Tenant success path
* Missing tenant
* Cross-tenant access
* Tenant-aware search
* Tenant-aware soft delete

## Logging Rules

Logs may include:

```text
tenantId
correlationId
```

Never log:

* JWT token
* secrets
* sensitive payloads
* full tenant configuration

## Example Input

```text
Create current tenant provider.
```

## Example Output

```text
CurrentTenantProvider.java
SecurityCurrentTenantProvider.java
TenantContext.java
TestCurrentTenantProvider.java
```

## AI Agent Rules

Agents must:

* Generate CurrentTenantProvider
* Use UUID tenant identifiers
* Centralize tenant resolution
* Keep JWT parsing out of services
* Keep tenant parsing out of controllers
* Validate ownership in services
* Pass tenant id explicitly to repositories
* Support tenant-aware specifications
* Support Kafka tenant context when needed
* Mock provider in unit tests
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated current tenant provider must not:

* Trust client-provided tenant ids by default
* Parse JWT in services
* Parse JWT in controllers
* Check permissions
* Hide cross-tenant access
* Return null tenant id silently
* Load tenant business aggregates by default
* Leak tenant context across threads
* Skip tests for tenant isolation

## Quality Checklist

Before finishing verify:

* Full target path is correct
* CurrentTenantProvider exists
* Implementation exists
* UUID tenant id is used
* Tenant resolution is centralized
* Services use provider
* Controllers do not parse tenant data
* Repositories receive tenant id
* Specifications include tenant predicates
* Kafka handling is considered
* Missing tenant fails safely
* Cross-tenant access fails
* Unit tests can mock provider
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

