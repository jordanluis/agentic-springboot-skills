---
name: create-current-user-provider
description: Generate CurrentUserProvider infrastructure for authenticated UUID user access in services, auditing, events, and tests without leaking Spring Security or JWT parsing into business code.
---

# Skill: Create Current User Provider

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready current user provider infrastructure following the jordanluis Enterprise Architecture.

CurrentUserProvider exposes authenticated user information through an abstraction so services, auditing, logging, and domain operations do not parse JWT tokens or depend directly on Spring Security internals.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-security-module/skill.md
* skills/create-tenant-context/skill.md
* skills/create-aop-auditing/skill.md
* skills/create-service/skill.md

## Output Location

Provider interface:

```text
src/main/java/{basePackage}/common/security/CurrentUserProvider.java
```

Provider implementation:

```text
src/main/java/{basePackage}/common/security/impl/SecurityCurrentUserProvider.java
```

Optional principal:

```text
src/main/java/{basePackage}/common/security/AuthenticatedUser.java
```

Optional test implementation:

```text
src/test/java/{basePackage}/common/security/TestCurrentUserProvider.java
```

## Provider Philosophy

Business code needs the current user id.

Business code does not need to know:

* JWT structure
* SecurityContext details
* Authentication implementation
* Token parsing rules

Use an abstraction.

## Interface Rules

Generate:

```java
public interface CurrentUserProvider {

    UUID getCurrentUserId();

    boolean isAuthenticated();
}
```

Optional:

```java
String getCurrentUsername();
```

only when the project needs it.

Keep the interface small.

## Implementation Rules

Generate:

```java
@Component
public class SecurityCurrentUserProvider
        implements CurrentUserProvider {
}
```

The implementation may read:

```java
SecurityContextHolder
```

because it is infrastructure code.

Services must not.

## Principal Rules

If using a custom principal, generate:

```java
public record AuthenticatedUser(
        UUID userId,
        UUID tenantId,
        String username,
        Collection<String> authorities) {
}
```

Do not expose passwords or tokens in the principal.

## Service Usage Rules

Services may inject:

```java
private final CurrentUserProvider currentUserProvider;
```

Use for:

* createdBy
* updatedBy
* deletedBy
* actorId in events
* ownership rules involving user id

Do not use it for permission checks.

## Auditing Rules

AOP auditing may use:

```java
CurrentUserProvider
```

to populate:

```text
createdBy
updatedBy
deletedBy
```

Avoid duplicating user audit extraction in every service.

## Exception Rules

If user is required but missing, throw:

```java
UnauthorizedException
```

or project standard authentication exception.

Do not return null from:

```java
getCurrentUserId()
```

unless project conventions explicitly allow nullable identity.

## Security Rules

CurrentUserProvider must not:

* Check permissions
* Decide authorization
* Load roles from database
* Load permissions from database
* Contain business logic

Authorization belongs in controllers through:

```java
@PreAuthorize
```

## Multi-Tenant Rules

Do not mix user and tenant responsibilities unless using a combined principal.

Tenant access should be exposed through:

```java
CurrentTenantProvider
```

CurrentUserProvider may expose tenant id only if the project uses a unified authenticated principal.

## Testing Rules

Unit tests should mock:

```java
CurrentUserProvider
```

Example:

```java
when(
    currentUserProvider.getCurrentUserId()
).thenReturn(userId);
```

Do not build SecurityContext in ordinary service unit tests.

## Logging Rules

Logs may include:

```text
userId
```

Do not log:

* JWT token
* password
* passwordHash
* secrets
* full principal payload

## Example Input

```text
Create current user provider.
```

## Example Output

```text
CurrentUserProvider.java
SecurityCurrentUserProvider.java
AuthenticatedUser.java
TestCurrentUserProvider.java
```

## AI Agent Rules

Agents must:

* Generate a small provider interface
* Keep SecurityContext access in infrastructure only
* Keep JWT parsing out of services
* Keep authorization out of the provider
* Use UUID user identifiers
* Support auditing use cases
* Support event actorId use cases
* Avoid sensitive data exposure
* Mock provider in unit tests
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated current user provider must not:

* Parse JWT in services
* Parse JWT in controllers
* Check permissions
* Return role names for authorization
* Expose tokens
* Expose passwords
* Load business entities
* Create circular dependencies with auth services
* Return nullable user id without a clear convention

## Quality Checklist

Before finishing verify:

* Full target path is correct
* CurrentUserProvider exists
* Implementation exists
* UUID user id is used
* SecurityContext access is isolated
* JWT parsing is not in services
* Authorization is not implemented in provider
* Auditing can use provider
* Events can use actor id
* Sensitive data is excluded
* Unit tests can mock provider
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

