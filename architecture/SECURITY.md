# Security Architecture

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

This document defines the security architecture used in enterprise Spring Boot applications and AI-assisted development workflows.

The goal is to provide a security model that is:

* Multi-tenant
* Scalable
* Explicit
* Auditable
* Microservice-ready
* Easy for AI coding agents to generate consistently

## 1. Security Philosophy

Security must be explicit.

The system should always answer:

* Who is the user?
* Which tenant does the user belong to?
* What permissions does the user have?
* Is the user allowed to perform this action?

Security decisions must be predictable and easy to review.

Avoid hidden authorization logic.

## 2. Authentication vs Authorization

Authentication and authorization are separate concerns.

Authentication answers:

```text
Who is the user?
```

Authorization answers:

```text
What can the user do?
```

Authentication is handled by:

```text
JWT
Security Filters
SecurityContext
```

Authorization is handled by:

```text
Authorities
Permissions
@PreAuthorize
```

## 3. Multi-Tenant Design

Multi-tenancy is a first-class architectural concern.

The security layer must always be capable of identifying:

```text
Tenant
User
Roles
Permissions
```

Recommended JWT claims:

```json
{
  "tenantId": "...",
  "userId": "...",
  "username": "...",
  "authorities": [...]
}
```

Security infrastructure must expose tenant information without requiring business services to parse JWTs.

## 4. Roles and Permissions

Roles and permissions are different concepts.

Roles represent organizational structures.

Examples:

```text
Admin
Administrator
Manager
Supervisor
Operator
Accountant
```

Role names are tenant-defined.

Role names may change over time.

Permissions represent system capabilities.

Examples:

```text
users.read
users.write
users.delete

roles.read
roles.write

inventory.read
inventory.write

billing.read
billing.write
```

Permissions are stable.

Permissions should not depend on role names.

## 5. Permission Model

Permissions are the source of authorization.

Controllers must authorize against permissions.

Never authorize against role names.

Good:

```java
@PreAuthorize("hasAuthority('users.write')")
```

Avoid:

```java
@PreAuthorize("hasRole('ADMIN')")
```

Role names are business configuration.

Permissions are technical capabilities.

## 6. Permission Definitions

Permissions should be defined in code and seeded into the database.

Recommended structure:

```java
public final class Permissions {

    public static final String USERS_READ = "users.read";
    public static final String USERS_WRITE = "users.write";
    public static final String USERS_DELETE = "users.delete";

    public static final String ROLES_READ = "roles.read";
    public static final String ROLES_WRITE = "roles.write";

    private Permissions() {
    }
}
```

Alternative:

```java
public enum Permission {
    USERS_READ("users.read"),
    USERS_WRITE("users.write"),
    USERS_DELETE("users.delete");
}
```

The preferred implementation is whichever provides the simplest developer experience.

## 7. Database Security Model

Recommended structure:

```text
tenant
user
role
permission

user_role
role_permission
```

Relationships:

```text
Tenant
 └─ Users

User
 └─ Roles

Role
 └─ Permissions
```

Permissions remain stable.

Roles remain configurable.

## 8. Controller Security

Controllers are responsible for endpoint authorization.

Controllers must use:

```java
@PreAuthorize(...)
```

Example:

```java
@PostMapping
@PreAuthorize("hasAuthority('users.write')")
public UserResponse create(
        @Valid @RequestBody CreateUserRequest request) {

    return userService.create(request);
}
```

Controllers must not contain authorization business rules.

Controllers only verify permissions.

## 9. Service Security

Services assume that permission checks have already passed.

Services focus on:

* Business logic
* Validation
* Transactions
* Domain decisions

Services should not duplicate controller permission checks.

## 10. Ownership Validation

Ownership validation is not the same as authorization.

Authorization:

```text
Can this user access users.write?
```

Ownership:

```text
Can this user modify THIS record?
```

Ownership checks belong in the service layer.

Example:

```java
if (!invoice.belongsTo(currentTenant)) {
    throw new AccessDeniedException(...);
}
```

Ownership checks are business rules.

Permission checks are security rules.

## 11. Current User Abstraction

Business code must not parse JWTs.

Business code must not depend directly on:

```java
SecurityContextHolder
```

Use abstractions.

Example:

```java
public interface CurrentUserProvider {

    UUID getCurrentUserId();

    boolean isAuthenticated();
}
```

## 12. Current Tenant Abstraction

Tenant information should be exposed through a dedicated abstraction.

Example:

```java
public interface CurrentTenantProvider {

    UUID getCurrentTenantId();

    boolean hasTenant();
}
```

Business services should not know how tenant information is extracted.

## 13. SecurityContext Population

Security filters are responsible for:

* JWT validation
* User identification
* Tenant identification
* Authority extraction
* SecurityContext creation

After authentication succeeds:

```text
JWT
 ↓
Security Filter
 ↓
SecurityContext
 ↓
Controller
 ↓
Service
```

## 14. Public Endpoints

Public endpoints should be explicitly declared.

Examples:

```text
/auth/login
/auth/refresh
/auth/register
/health
/actuator/health
```

Avoid implicit public access.

Public access should always be intentional.

## 15. Tenant Isolation

Tenant isolation is mandatory.

A tenant must never access:

* Another tenant's users
* Another tenant's inventory
* Another tenant's billing
* Another tenant's reports

Security must enforce tenant boundaries.

Business services must validate tenant ownership where necessary.

## 16. Security and Auditing

Security and auditing work together.

Security provides:

```text
Current User
Current Tenant
Authorities
```

Auditing uses:

```text
createdBy
updatedBy
deletedBy
```

from the authenticated context.

## 17. Security Logging

Security-related events should be logged.

Examples:

```text
Login Success
Login Failure
Access Denied
Permission Failure
Role Assignment
Permission Assignment
Token Refresh
```

Sensitive information must never be logged.

Never log:

```text
Passwords
JWT tokens
Secrets
API Keys
```

## 18. Security Exceptions

Security exceptions should be centralized.

Recommended exceptions:

```java
UnauthorizedException
AccessDeniedException
TenantAccessDeniedException
```

Global exception handlers should convert these into consistent API responses.

## 19. Future Microservices

The security architecture must remain valid after module extraction.

Microservices should continue using:

```text
JWT
Tenant Context
Authorities
Permissions
```

without depending on role names.

Authorization must remain permission-based.

## 20. Agentic Development Rules

AI coding agents must:

* Use permission-based authorization
* Use @PreAuthorize
* Avoid role-based authorization
* Respect tenant isolation
* Use CurrentUserProvider
* Use CurrentTenantProvider
* Avoid parsing JWTs in business code
* Keep authorization in controllers
* Keep ownership validation in services
* Use explicit permissions
* Follow multi-tenant principles

## 21. Quality Checklist

Before generating security-related code verify:

* Multi-tenancy is supported
* Permissions are explicit
* Controllers use @PreAuthorize
* Authorization is permission-based
* Role names are not hardcoded
* Services do not parse JWTs
* Tenant context is available
* Current user abstraction exists
* Current tenant abstraction exists
* Ownership validation is handled separately
* Sensitive information is not logged
* Security exceptions are centralized
* Code compiles with Spring Boot 3+


---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 jordanluis@gmail.com