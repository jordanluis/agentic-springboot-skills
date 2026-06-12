---
name: create-permission
description: Generate stable permission constants, permission seed migrations, controller @PreAuthorize usage, and tenant-aware dynamic role integration following the jordanluis Enterprise Architecture.
---

# Skill: Create Permission

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready permission definitions following the jordanluis Enterprise Architecture.

Permissions are stable technical capabilities used for authorization.

Roles are dynamic business configuration.

Generated permissions must support Spring Security 6, multi-tenancy, dynamic roles, Flyway seed data, and future microservice extraction.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-security-module/skill.md
* skills/create-controller/skill.md
* skills/create-flyway-migration/skill.md
* skills/create-feature/skill.md

## Output Location

Module permission constants:

```text
src/main/java/{basePackage}/{module}/constant/{ModuleName}Permissions.java
```

Shared permission constants when required:

```text
src/main/java/{basePackage}/common/security/Permissions.java
```

Flyway permission seed:

```text
src/main/resources/db/migration/V{version}__seed_{module}_permissions.sql
```

Optional permission documentation:

```text
docs/permissions/{module}-permissions.md
```

## Permission Philosophy

Authorization must be permission-based.

Authentication identifies the user.

Authorization validates what the user can do.

Roles are configurable per tenant.

Permissions are stable across tenants.

Controllers authorize.

Services execute business logic.

## Permission Naming Rules

Use lowercase dot notation.

Recommended format:

```text
{module}.{action}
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
inventory.delete
```

Feature-specific examples:

```text
invoices.approve
payments.refund
reports.export
```

## Standard Permissions

For CRUD resources generate:

```text
{module}.read
{module}.write
{module}.delete
```

Use:

```text
read
```

for list, search, detail, and lookup endpoints.

Use:

```text
write
```

for create and update endpoints.

Use:

```text
delete
```

for soft delete endpoints.

## Permission Constant Rules

Generate final utility classes.

Example:

```java
public final class UsersPermissions {

    public static final String USERS_READ =
        "users.read";

    public static final String USERS_WRITE =
        "users.write";

    public static final String USERS_DELETE =
        "users.delete";

    private UsersPermissions() {
    }
}
```

Constants must:

* Be `public static final String`
* Use uppercase snake case names
* Use lowercase dot notation values
* Be stable over time
* Match seeded database permissions

## Controller Usage Rules

Controllers must use permissions through:

```java
@PreAuthorize
```

Example:

```java
@PreAuthorize("hasAuthority('users.read')")
```

When constants exist:

```java
@PreAuthorize(
    "hasAuthority(T(com.jordanluis.users.constant.UsersPermissions).USERS_READ)"
)
```

## Role Rules

Do not generate role-based authorization.

Bad:

```java
@PreAuthorize("hasRole('ADMIN')")
```

Good:

```java
@PreAuthorize("hasAuthority('users.write')")
```

Role names are tenant-defined.

Permissions are system-defined.

## Database Rules

Permissions should be persisted and assigned to roles.

Recommended table:

```text
permissions
```

Minimum fields:

```java
UUID id
String code
String description
```

If permissions extend `BaseEntity`, include audit fields.

## Flyway Seed Rules

Generate Flyway seed data for new permissions.

Example:

```sql
insert into permissions (
    id,
    code,
    description,
    created_at,
    updated_at
)
values
(
    gen_random_uuid(),
    'users.read',
    'Read users',
    now(),
    now()
),
(
    gen_random_uuid(),
    'users.write',
    'Create and update users',
    now(),
    now()
),
(
    gen_random_uuid(),
    'users.delete',
    'Delete users',
    now(),
    now()
);
```

Use:

```sql
on conflict (code) do nothing
```

when the permissions table has a unique constraint on code and the project allows idempotent seeds.

## Unique Constraint Rules

Permission codes must be unique.

Example:

```sql
alter table permissions
add constraint uk_permissions_code
unique (code);
```

## Multi-Tenant Rules

Permission definitions are global.

Role assignments are tenant-aware.

Do not duplicate permission definitions per tenant unless explicitly required.

Tenant-specific behavior belongs in:

```text
roles
role_permissions
user_roles
```

not in permission constants.

## Module Ownership Rules

Each module owns its permissions.

Example:

```text
users module
 └── UsersPermissions
```

Shared permissions belong in common security only when truly cross-cutting.

Avoid placing business module permissions in common packages.

## Security Rules

Permissions must not:

* Depend on role names
* Depend on usernames
* Depend on tenant names
* Contain business secrets
* Change meaning over time

If behavior changes, create a new permission.

## Migration Rules

When generating new permissions:

* Add constants
* Add Flyway seed data
* Add controller usage
* Update documentation when available
* Add or update tests for secured endpoints

## Testing Rules

Permission changes should be tested through controller or security tests.

Verify:

* User with permission can access endpoint
* User without permission receives 403
* Role names are not required
* Tenant ownership is still validated in services

## Example Input

```text
Create permissions for inventory module.
```

## Example Output

```text
InventoryPermissions.java
V12__seed_inventory_permissions.sql
Controller @PreAuthorize usage
Permission test updates
```

Generated permissions:

```text
inventory.read
inventory.write
inventory.delete
```

## AI Agent Rules

Agents must:

* Read security architecture before generating permissions
* Use permission-based authorization
* Avoid role-based authorization
* Generate module-owned permission constants
* Seed permissions with Flyway when database persistence exists
* Use stable permission names
* Keep permissions lowercase dot notation
* Use tenant-aware role assignment concepts
* Update controllers with `@PreAuthorize`
* Add tests for secured endpoints when needed
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated permissions must not:

* Use `hasRole`
* Hardcode role names
* Depend on tenant names
* Be generated only in memory when database seeding is required
* Change existing permission meaning
* Place business permissions in common packages without reason
* Skip controller security updates
* Skip Flyway seeds when permissions are persisted

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Permission constants exist
* Permission values use lowercase dot notation
* Constant names use uppercase snake case
* Controller uses `@PreAuthorize`
* Controller uses permissions, not roles
* Flyway seed exists when required
* Permission code uniqueness exists
* Permissions are stable
* Module ownership is respected
* Multi-tenant role assignment is considered
* Tests cover secured endpoints when needed
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

