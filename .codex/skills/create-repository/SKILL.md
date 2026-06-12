---
name: create-repository
description: Generate Spring Data JPA repositories using JpaRepository<Entity, UUID>, soft-delete-aware methods, tenant-aware queries, derived queries, and clean module-private persistence boundaries.
---

# Skill: Create Repository

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Spring Data JPA repositories following the jordanluis Enterprise Architecture.

Repositories are responsible only for persistence access.

Repositories must never contain business logic.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/{module}/repository/{EntityName}Repository.java
```

## Repository Rules

Repositories must:

* Extend JpaRepository
* Use UUID identifiers
* Remain module-private
* Avoid business logic
* Avoid security logic
* Avoid validation logic
* Avoid DTO mapping
* Respect soft delete

## Base Repository Pattern

Example:

```java
package com.jordanluis.users.repository;

import com.jordanluis.users.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {
}
```

## UUID Rules

All repositories must use:

```java
JpaRepository<Entity, UUID>
```

Never use:

```java
Long
Integer
String
```

unless explicitly requested.

## Soft Delete Rules

Entities inherit:

```java
deletedAt
deletedBy
```

from BaseEntity.

Repositories should provide methods that ignore deleted records.

Examples:

```java
Optional<User> findByIdAndDeletedAtIsNull(UUID id);
```

```java
boolean existsByEmailAndDeletedAtIsNull(String email);
```

```java
List<User> findAllByDeletedAtIsNull();
```

## Query Rules

Prefer derived queries.

Good:

```java
findByEmailAndDeletedAtIsNull
```

```java
existsByCodeAndDeletedAtIsNull
```

```java
findAllByStatusAndDeletedAtIsNull
```

Avoid unnecessary JPQL.

## JPQL Rules

Use JPQL only when:

* Aggregation is required
* Complex filtering exists
* Performance justifies it

Example:

```java
@Query("""
    select count(u)
    from User u
    where u.deletedAt is null
""")
long countActiveUsers();
```

## Native Query Rules

Avoid native queries by default.

Use native SQL only when:

* Vendor-specific features are required
* Performance requires it
* JPQL cannot express the query adequately

## Pagination Rules

Use Spring Data pagination.

Example:

```java
Page<User> findAllByDeletedAtIsNull(Pageable pageable);
```

## Sorting Rules

Prefer Pageable sorting.

Avoid custom sorting methods unless necessary.

## Multi-Tenant Rules

If the entity contains:

```java
UUID tenantId;
```

repositories should provide tenant-aware methods.

Example:

```java
Optional<User> findByIdAndTenantIdAndDeletedAtIsNull(
    UUID id,
    UUID tenantId
);
```

```java
List<User> findAllByTenantIdAndDeletedAtIsNull(
    UUID tenantId
);
```

## Security Rules

Repositories must never:

* Check permissions
* Read SecurityContext
* Parse JWT
* Validate ownership

These responsibilities belong elsewhere.

## DTO Rules

Repositories must never return DTOs.

Bad:

```java
UserResponse findUser(...)
```

Good:

```java
User findById(...)
```

Mapping belongs to services or mappers.

## Cross Module Rules

Repositories must not be accessed directly from other modules.

Bad:

```text
Inventory
 ↓
UserRepository
```

Good:

```text
Inventory
 ↓
UserLookupService
 ↓
Users Module
```

## Example Input

```text
Create repository for User entity.

Fields:

email
status
tenantId
```

## Example Output

```java
package com.jordanluis.users.repository;

import com.jordanluis.users.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {

    Optional<User> findByIdAndDeletedAtIsNull(UUID id);

    Optional<User> findByEmailAndDeletedAtIsNull(String email);

    boolean existsByEmailAndDeletedAtIsNull(String email);

    Optional<User> findByIdAndTenantIdAndDeletedAtIsNull(
        UUID id,
        UUID tenantId
    );
}
```

## Generated Methods

Generate methods when appropriate:

```java
findByIdAndDeletedAtIsNull
existsBy...AndDeletedAtIsNull
findAllByDeletedAtIsNull
findByCodeAndDeletedAtIsNull
findByNameAndDeletedAtIsNull
```

## Quality Checklist

Before finishing verify:

* Repository extends JpaRepository
* UUID is used as identifier
* No business logic exists
* No DTOs are returned
* No security logic exists
* Soft delete is respected
* Multi-tenant queries exist when required
* Derived queries are preferred
* Package naming is correct
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

