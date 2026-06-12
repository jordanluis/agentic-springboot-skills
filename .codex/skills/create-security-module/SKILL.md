---
name: create-security-module
description: Generate a multi-tenant Spring Security 6 module with JWT authentication, stable permissions, dynamic roles, tenant context, current user providers, login, refresh, and permission-based authorization.
---

# Skill: Create Security Module

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a complete multi-tenant security module following the jordanluis Enterprise Architecture.

The generated solution must support:

* JWT Authentication
* Permission-based Authorization
* Multi-Tenancy
* Dynamic Roles
* Stable Permissions
* Spring Security 6
* Spring Boot 3+

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Security Philosophy

Authentication identifies users.

Authorization validates permissions.

Role names are configurable.

Permissions are stable.

Controllers authorize.

Services execute business logic.

Repositories never perform security operations.

## Output Structure

Generate:

```text
auth
├── config
├── constant
├── controller
├── dto
│   ├── request
│   └── response
├── entity
├── enums
├── mapper
├── repository
├── security
├── service
│   └── impl
└── validator
```

## Required Entities

Generate:

```text
Tenant
User
Role
Permission
```

Join entities:

```text
UserRole
RolePermission
```

## Tenant Entity

Responsibilities:

```text
Tenant ownership
Tenant isolation
Tenant identification
```

Minimum fields:

```java
UUID id
String code
String name
Boolean active
```

## User Entity

Minimum fields:

```java
UUID id
UUID tenantId
String username
String email
String passwordHash
Boolean active
```

Must extend:

```java
BaseEntity
```

## Role Entity

Minimum fields:

```java
UUID id
UUID tenantId
String code
String name
Boolean active
```

Role names are tenant configurable.

## Permission Entity

Minimum fields:

```java
UUID id
String code
String description
```

Examples:

```text
users.read
users.write
users.delete

roles.read
roles.write

inventory.read
inventory.write
```

## Permission Constants

Generate:

```java
public final class Permissions {
}
```

Example:

```java
public static final String USERS_READ =
    "users.read";

public static final String USERS_WRITE =
    "users.write";
```

Permissions should be seeded into the database.

## Required Security Components

Generate:

```text
SecurityConfig
JwtAuthenticationFilter
JwtTokenProvider
CurrentUserProvider
CurrentTenantProvider
```

## SecurityConfig Rules

Generate:

```java
@Configuration
@EnableMethodSecurity
```

Use:

```java
SecurityFilterChain
```

Disable:

```java
session state
csrf
```

Use:

```java
JWT
```

## JWT Rules

JWT must contain:

```text
tenantId
userId
username
authorities
```

Example payload:

```json
{
  "tenantId": "...",
  "userId": "...",
  "username": "...",
  "authorities": [...]
}
```

## Authentication Flow

```text
Request
 ↓
JwtAuthenticationFilter
 ↓
JWT Validation
 ↓
SecurityContext
 ↓
Controller
 ↓
Service
```

## CurrentUserProvider

Generate:

```java
public interface CurrentUserProvider {

    UUID getCurrentUserId();

    boolean isAuthenticated();
}
```

## CurrentTenantProvider

Generate:

```java
public interface CurrentTenantProvider {

    UUID getCurrentTenantId();

    boolean hasTenant();
}
```

## Controller Security Rules

Use:

```java
@PreAuthorize(
    "hasAuthority('users.write')"
)
```

Never use:

```java
@PreAuthorize(
    "hasRole('ADMIN')"
)
```

## Service Security Rules

Services must not:

* Parse JWT
* Access SecurityContext directly
* Check permissions
* Read authorities

Use:

```java
CurrentUserProvider
CurrentTenantProvider
```

## Multi-Tenant Rules

Tenant isolation is mandatory.

Users may only access:

```text
their own tenant
```

Cross-tenant access must fail.

## Login Endpoint

Generate:

```text
POST /auth/login
```

Request:

```java
username
password
```

Response:

```java
accessToken
expiresAt
```

## Refresh Endpoint

Generate:

```text
POST /auth/refresh
```

## Public Endpoints

Allow:

```text
/auth/login
/auth/refresh
/health
/actuator/health
```

Everything else requires authentication.

## Password Rules

Store:

```text
passwordHash
```

Use:

```java
BCryptPasswordEncoder
```

Never store plain text passwords.

## Exception Rules

Use:

```java
UnauthorizedException
AccessDeniedException
TenantAccessDeniedException
```

## Audit Rules

Authentication events may be audited.

Examples:

```text
LOGIN_SUCCESS
LOGIN_FAILED
TOKEN_REFRESH
```

## Seed Data Rules

Generate seed scripts for:

```text
permissions
```

Do not generate default tenant roles unless requested.

## Example Input

```text
Create a multi-tenant security module.
```

## Example Output

```text
Tenant
User
Role
Permission

SecurityConfig
JwtAuthenticationFilter
JwtTokenProvider

CurrentUserProvider
CurrentTenantProvider

Login API
Refresh API
```

## Quality Checklist

Before finishing verify:

* Multi-tenancy exists
* JWT exists
* SecurityConfig exists
* Permissions are stable
* Roles are dynamic
* Controllers use @PreAuthorize
* Services do not parse JWT
* CurrentUserProvider exists
* CurrentTenantProvider exists
* BCrypt is used
* Passwords are hashed
* Tenant isolation exists
* Public endpoints are defined
* Permission constants exist
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

