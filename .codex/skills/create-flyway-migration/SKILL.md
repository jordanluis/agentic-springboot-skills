---
name: create-flyway-migration
description: Generate PostgreSQL Flyway migrations with UUID primary keys, BaseEntity columns, tenant_id, explicit constraints, indexes, soft delete support, and production-safe schema changes.
---

# Skill: Create Flyway Migration

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Flyway database migrations following the jordanluis Enterprise Architecture.

Database schema changes must be:

* Versioned
* Reviewable
* Safe for production environments
* Compatible with modular monoliths
* Ready for future microservice extraction

## Architecture References

Before generating SQL, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate migrations in:

```text
src/main/resources/db/migration
```

## Naming Rules

Use Flyway versioned migration format:

```text
V{version}__{description}.sql
```

Examples:

```text
V1__create_users_table.sql
V2__create_roles_table.sql
V3__create_user_roles_table.sql
V4__add_status_to_users.sql
```

## SQL Style Rules

Use:

* lowercase table names
* lowercase column names
* snake_case naming
* explicit constraint names
* explicit index names
* UUID primary keys
* PostgreSQL-compatible SQL

## Base Entity Columns

Tables for entities extending `BaseEntity` must include:

```sql
id uuid primary key,
created_at timestamp not null,
updated_at timestamp not null,
deleted_at timestamp null,
created_by uuid null,
updated_by uuid null,
deleted_by uuid null
```

## UUID Rules

Use UUID identifiers by default.

Example:

```sql
id uuid primary key
```

Do not use auto-increment numeric IDs unless explicitly requested.

## Table Creation Example

```sql
create table users (
    id uuid primary key,
    tenant_id uuid not null,
    first_name varchar(120) not null,
    last_name varchar(120) not null,
    email varchar(255) not null,
    status varchar(50) not null,
    created_at timestamp not null,
    updated_at timestamp not null,
    deleted_at timestamp null,
    created_by uuid null,
    updated_by uuid null,
    deleted_by uuid null
);
```

## Unique Constraint Rules

Use explicit constraint names.

Example:

```sql
alter table users
add constraint uk_users_tenant_email
unique (tenant_id, email);
```

Prefer tenant-scoped uniqueness for tenant-owned data.

Good:

```sql
unique (tenant_id, email)
```

Avoid global uniqueness unless required.

## Foreign Key Rules

Use explicit foreign key names.

Example:

```sql
alter table users
add constraint fk_users_tenant
foreign key (tenant_id)
references tenants (id);
```

## Index Rules

Add indexes for:

* foreign keys
* tenant_id
* deleted_at
* frequently searched fields
* status fields when queried often

Examples:

```sql
create index idx_users_tenant_id
on users (tenant_id);

create index idx_users_deleted_at
on users (deleted_at);

create index idx_users_status
on users (status);
```

## Soft Delete Rules

Generated tables must support soft delete.

Use:

```sql
deleted_at timestamp null,
deleted_by uuid null
```

Do not generate physical delete logic.

## Multi-Tenant Rules

Tenant-aware tables must include:

```sql
tenant_id uuid not null
```

Tenant-aware queries should be supported by indexes.

Example:

```sql
create index idx_users_tenant_deleted
on users (tenant_id, deleted_at);
```

## Permission Seed Rules

Permissions may be seeded using Flyway.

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

## Extension Rules

If using PostgreSQL UUID generation, include:

```sql
create extension if not exists pgcrypto;
```

before using:

```sql
gen_random_uuid()
```

## Enum Persistence Rules

Java enums are persisted as strings.

Use:

```sql
varchar(50)
```

unless PostgreSQL enum types are explicitly requested.

## Data Migration Rules

For production-safe changes:

1. Add nullable column.
2. Backfill data.
3. Add not-null constraint in a later migration.

Avoid risky one-step migrations.

## Destructive Operation Rules

Avoid:

```sql
drop table
drop column
truncate
delete from
```

unless explicitly requested.

Destructive operations must include a warning in the generated output.

## Audit Log Rules

Audit log tables should be append-only.

Avoid update or delete operations on audit log records during normal application execution.

## Example Input

```text
Create Flyway migration for User entity.

Fields:
- tenantId UUID required
- firstName String required max 120
- lastName String required max 120
- email String required max 255
- status UserStatus required

Unique:
- tenantId + email
```

## Example Output

```text
V1__create_users_table.sql
```

with:

* users table
* BaseEntity columns
* tenant_id
* unique constraints
* indexes
* foreign keys

## AI Agent Rules

Agents must:

* Generate PostgreSQL-compatible SQL
* Use UUID IDs
* Include BaseEntity columns
* Include tenant_id when tenant-aware
* Use explicit constraint names
* Use explicit index names
* Avoid destructive operations
* Respect soft delete
* Use snake_case naming
* Prefer tenant-scoped uniqueness

## Quality Checklist

Before finishing verify:

* Migration file name follows Flyway format
* Table names are snake_case
* Column names are snake_case
* UUID primary key exists
* BaseEntity columns exist
* tenant_id exists when required
* Unique constraints are explicit
* Foreign keys are explicit
* Indexes are explicit
* Soft delete columns exist
* No unsafe destructive SQL exists
* SQL is PostgreSQL compatible

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

