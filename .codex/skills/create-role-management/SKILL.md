---
name: create-role-management
description: Generate tenant-aware dynamic role management with Role, Permission, RolePermission, UserRole, DTOs, services, controllers, Flyway migrations, and permission-based authorization.
---

# Skill: Create Role Management

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready role management following the jordanluis Enterprise Architecture.

Role management allows tenants to configure business roles and assign stable permissions to those roles.

Roles are dynamic.

Permissions are stable.

Authorization must remain permission-based.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-security-module/skill.md
* skills/create-permission/skill.md
* skills/create-crud/skill.md
* skills/create-flyway-migration/skill.md
* skills/create-controller/skill.md
* skills/create-service/skill.md

## Output Location

Role module files:

```text
src/main/java/{basePackage}/auth
```

or module-specific location:

```text
src/main/java/{basePackage}/{module}
```

Role entities:

```text
src/main/java/{basePackage}/auth/entity
```

Role DTOs:

```text
src/main/java/{basePackage}/auth/dto/request
src/main/java/{basePackage}/auth/dto/response
```

Role services:

```text
src/main/java/{basePackage}/auth/service
src/main/java/{basePackage}/auth/service/impl
```

Role controller:

```text
src/main/java/{basePackage}/auth/controller/RoleController.java
```

Flyway migrations:

```text
src/main/resources/db/migration
```

## Role Philosophy

Roles represent tenant-defined business groupings.

Examples:

```text
Administrator
Manager
Operator
Accountant
Warehouse Supervisor
```

Role names may change.

Permissions must not change meaning.

Controllers authorize using permissions, not role names.

## Required Components

Generate:

```text
Role
Permission
RolePermission
UserRole
CreateRoleRequest
UpdateRoleRequest
AssignPermissionsRequest
RoleResponse
PermissionResponse
RoleRepository
PermissionRepository
RolePermissionRepository
UserRoleRepository
RoleMapper
RoleService
RoleServiceImpl
RoleController
```

Generate only missing components when extending an existing security module.

## Role Entity Rules

Role entity minimum fields:

```java
UUID tenantId;
String code;
String name;
String description;
Boolean active;
```

Role must extend:

```java
BaseEntity
```

Role code should be tenant-scoped.

Example:

```text
unique (tenant_id, code)
```

## Permission Entity Rules

Permission entity minimum fields:

```java
String code;
String description;
Boolean active;
```

Permissions are global by default.

Do not tenant-scope permission definitions unless explicitly required.

## Role Permission Rules

RolePermission joins:

```text
role
permission
```

Minimum fields:

```java
UUID roleId;
UUID permissionId;
```

For tenant-aware designs, role tenant ownership is validated through the role.

## User Role Rules

UserRole joins:

```text
user
role
```

Minimum fields:

```java
UUID tenantId;
UUID userId;
UUID roleId;
```

User role assignment must be tenant-aware.

## Permission Rules

Role management endpoints require explicit permissions.

Recommended:

```text
roles.read
roles.write
roles.delete
roles.assign-permissions
users.assign-roles
```

Never use:

```java
hasRole("ADMIN")
```

Use:

```java
hasAuthority("roles.write")
```

## DTO Rules

Generate DTOs.

Example:

```java
public class CreateRoleRequest {

    @NotBlank
    @Size(max = 80)
    private String code;

    @NotBlank
    @Size(max = 120)
    private String name;

    @Size(max = 255)
    private String description;
}
```

Do not expose entities.

## Service Rules

Services must:

* Validate tenant ownership
* Validate unique role code per tenant
* Validate permission codes exist
* Assign permissions transactionally
* Assign roles to users transactionally
* Avoid permission checks
* Avoid JWT parsing

Use:

```java
CurrentTenantProvider
CurrentUserProvider
```

when needed.

## Controller Rules

Controllers must:

* Use DTOs
* Use `@PreAuthorize`
* Use permission constants when available
* Delegate to services
* Avoid repository access
* Avoid tenant ownership logic

Example:

```java
@PostMapping("/{id}/permissions")
@PreAuthorize("hasAuthority('roles.assign-permissions')")
public RoleResponse assignPermissions(
        @PathVariable
        UUID id,

        @Valid
        @RequestBody
        AssignPermissionsRequest request) {

    return roleService.assignPermissions(
        id,
        request
    );
}
```

## Multi-Tenant Rules

Roles are tenant-owned.

Permissions are global by default.

Role assignments are tenant-owned.

Services must reject:

```text
assigning another tenant's role
assigning a role to another tenant's user
updating another tenant's role
deleting another tenant's role
```

## Flyway Rules

Generate migrations for:

```text
roles
permissions
role_permissions
user_roles
```

Use:

* UUID primary keys
* tenant_id where required
* explicit foreign keys
* explicit unique constraints
* explicit indexes
* BaseEntity columns
* PostgreSQL-compatible SQL

## Soft Delete Rules

Roles should use soft delete.

Deleting a role must not physically delete records.

Consider preventing role deletion when active users are assigned.

## Audit Rules

Role changes should be auditable.

Important actions:

```text
ROLE_CREATED
ROLE_UPDATED
ROLE_DELETED
PERMISSIONS_ASSIGNED
ROLE_ASSIGNED_TO_USER
```

## Testing Rules

Generate tests for:

* Create role
* Duplicate role code per tenant
* Assign permissions
* Assign invalid permission
* Assign role to user
* Cross-tenant role access
* Permission enforcement
* Soft delete

## Example Input

```text
Create role management.
```

## Example Output

```text
Role
Permission
RolePermission
UserRole
Role DTOs
RoleRepository
RoleMapper
RoleService
RoleServiceImpl
RoleController
Flyway migrations
Tests
```

## AI Agent Rules

Agents must:

* Keep roles dynamic
* Keep permissions stable
* Use permission-based authorization
* Never authorize by role name
* Tenant-scope roles
* Validate ownership in services
* Use DTOs for APIs
* Use UUID identifiers
* Use Flyway migrations
* Use soft delete
* Avoid exposing entities
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated role management must not:

* Use `hasRole`
* Hardcode admin role names
* Expose Role entities through APIs
* Allow cross-tenant role assignment
* Physically delete roles by default
* Parse JWT in services
* Inject repositories into controllers
* Store duplicate role codes within a tenant
* Skip permission seed data

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Role entity exists
* Permission entity exists or is reused
* Join entities exist
* DTOs exist
* Repositories use UUID
* Service interface exists
* Service implementation exists
* Controller uses `@PreAuthorize`
* Permissions are used, not roles
* Tenant ownership is validated
* Flyway migrations exist
* Unique constraints exist
* Soft delete is respected
* Tests cover assignment and tenant isolation
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

