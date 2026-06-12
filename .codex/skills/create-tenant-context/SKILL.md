---
name: create-tenant-context
description: Generate tenant context infrastructure with ThreadLocal context, CurrentTenantProvider, filters, Kafka tenant execution helpers, cleanup rules, and centralized tenant resolution.
---

# Skill: Create Tenant Context

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready tenant context infrastructure following the jordanluis Enterprise Architecture.

Tenant context centralizes tenant resolution so controllers and services do not parse JWT tokens, headers, or security internals directly.

Tenant context is required for multi-tenant isolation, auditing, logging, search, persistence filtering, Kafka event processing, and future microservice extraction.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-security-module/skill.md
* skills/create-service/skill.md
* skills/create-search-endpoint/skill.md
* skills/create-filter-specification/skill.md
* skills/create-kafka-consumer/skill.md

## Output Location

Tenant context:

```text
src/main/java/{basePackage}/common/tenant/TenantContext.java
```

Current tenant provider:

```text
src/main/java/{basePackage}/common/security/CurrentTenantProvider.java
```

Provider implementation:

```text
src/main/java/{basePackage}/common/security/impl/SecurityCurrentTenantProvider.java
```

Optional filter:

```text
src/main/java/{basePackage}/common/tenant/TenantContextFilter.java
```

Optional Kafka helper:

```text
src/main/java/{basePackage}/common/tenant/TenantContextExecutor.java
```

## Tenant Context Philosophy

Tenant isolation is mandatory by default.

Every tenant-owned operation must know:

```text
current tenant id
```

Tenant resolution must be centralized.

Business services must not parse:

* JWT tokens
* HTTP headers
* SecurityContext internals
* Kafka headers

## Tenant Context Rules

Generate a tenant context holder only for infrastructure use.

Example:

```java
public final class TenantContext {

    private static final ThreadLocal<UUID> CURRENT_TENANT =
        new ThreadLocal<>();

    private TenantContext() {
    }

    public static void setTenantId(
            UUID tenantId) {

        CURRENT_TENANT.set(tenantId);
    }

    public static UUID getTenantId() {

        return CURRENT_TENANT.get();
    }

    public static void clear() {

        CURRENT_TENANT.remove();
    }
}
```

Thread-local context must always be cleared.

## CurrentTenantProvider Rules

Generate:

```java
public interface CurrentTenantProvider {

    UUID getCurrentTenantId();

    boolean hasTenant();
}
```

Services depend on this abstraction.

Services must not depend directly on `TenantContext` unless project conventions allow it.

## Provider Implementation Rules

Provider implementation may read tenant information from:

```text
SecurityContext
TenantContext
```

Example:

```java
@Component
public class SecurityCurrentTenantProvider
        implements CurrentTenantProvider {
}
```

Use SecurityContext only inside infrastructure code.

Do not spread SecurityContext access into business modules.

## JWT Rules

JWT should contain:

```text
tenantId
userId
username
authorities
```

Tenant context should be populated after JWT validation.

Security filters may set tenant context.

Services must not parse JWT claims.

## Filter Rules

If generating an HTTP filter, use:

```java
OncePerRequestFilter
```

Always clear tenant context in:

```java
finally
```

Example:

```java
try {
    filterChain.doFilter(
        request,
        response
    );
}
finally {
    TenantContext.clear();
}
```

## Service Usage Rules

Services must use:

```java
CurrentTenantProvider
```

Example:

```java
UUID tenantId =
    currentTenantProvider.getCurrentTenantId();
```

Then apply tenant-aware repository queries:

```java
findByIdAndTenantIdAndDeletedAtIsNull(
    id,
    tenantId
)
```

## Repository Rules

Repositories must receive tenant id explicitly.

Good:

```java
findAllByTenantIdAndDeletedAtIsNull(
    tenantId,
    pageable
)
```

Avoid hidden tenant filtering in repositories unless the project has an approved Hibernate filter strategy.

## Controller Rules

Controllers must not:

* Accept tenant id for ordinary tenant-owned operations
* Parse JWT tokens
* Read SecurityContext directly
* Validate ownership

Controllers delegate to services.

## Kafka Rules

Kafka consumers must preserve tenant context from event payload or headers.

Example:

```java
tenantContextExecutor.runWithTenant(
    event.getTenantId(),
    () -> handlerService.handle(event)
);
```

Always clear context after processing.

## Tenant Context Executor Rules

Generate helper when asynchronous processing requires tenant context.

Example:

```java
@Component
public class TenantContextExecutor {

    public void runWithTenant(
            UUID tenantId,
            Runnable runnable) {

        try {
            TenantContext.setTenantId(tenantId);
            runnable.run();
        }
        finally {
            TenantContext.clear();
        }
    }
}
```

## Multi-Tenant Entity Rules

Tenant-owned entities must include:

```java
@Column(name = "tenant_id", nullable = false)
private UUID tenantId;
```

Tenant id should be set during create operations from the current tenant context.

Do not trust tenant id from client request DTOs for ordinary tenant-owned data.

## Exception Rules

When tenant context is required but missing, throw:

```java
TenantAccessDeniedException
```

or:

```java
UnauthorizedException
```

according to project conventions.

Cross-tenant access must fail.

## Logging Rules

Logs may include:

```text
tenantId
correlationId
userId
```

Never log:

* JWT tokens
* secrets
* passwords
* sensitive payloads

## Testing Rules

Tests must verify:

* Tenant context is resolved
* Tenant context is cleared
* Services use current tenant
* Cross-tenant access fails
* Search filters include tenant id
* Kafka consumers set and clear tenant context when needed

## Example Input

```text
Create tenant context infrastructure.
```

## Example Output

```text
TenantContext.java
CurrentTenantProvider.java
SecurityCurrentTenantProvider.java
TenantContextFilter.java
TenantContextExecutor.java
```

## AI Agent Rules

Agents must:

* Treat multi-tenancy as default
* Centralize tenant resolution
* Generate `CurrentTenantProvider`
* Keep JWT parsing out of business services
* Keep tenant ownership validation in services
* Clear thread-local context in finally blocks
* Include Kafka tenant context handling when needed
* Avoid accepting tenant id from ordinary clients
* Use UUID tenant identifiers
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated tenant context must not:

* Leak tenant context across requests
* Parse JWT in services
* Parse JWT in controllers
* Trust client-provided tenant ids by default
* Use role names for tenant decisions
* Hide business ownership checks
* Skip context cleanup
* Store sensitive data in thread-local context

## Quality Checklist

Before finishing verify:

* Full target path is correct
* TenantContext exists when needed
* CurrentTenantProvider exists
* Provider implementation exists
* Tenant context is cleared safely
* Services use CurrentTenantProvider
* Controllers do not parse tenant data
* Repositories receive tenant id explicitly
* Tenant-owned entities include tenant_id
* Cross-tenant access fails
* Kafka context is handled when needed
* Sensitive data is not logged
* Tests cover tenant isolation
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

