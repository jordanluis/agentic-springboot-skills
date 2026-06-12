---
name: create-filter-specification
description: Generate Spring Data JPA filter specifications for dynamic search with optional predicates, tenant filtering, soft-delete filtering, Pageable support, and DTO-driven request filters.
---

# Skill: Create Filter Specification

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Spring Data JPA specifications for dynamic filtering following the jordanluis Enterprise Architecture.

Filter specifications keep query construction isolated from controllers and services while supporting search endpoints, pagination, sorting, tenant isolation, and soft delete.

Specifications must remain persistence-focused.

They must not contain business decisions.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-search-endpoint/skill.md
* skills/create-pagination/skill.md
* skills/create-repository/skill.md
* skills/create-service/skill.md
* skills/create-dto/skill.md

## Output Location

Specification:

```text
src/main/java/{basePackage}/{module}/repository/specification/{EntityName}Specification.java
```

Search request:

```text
src/main/java/{basePackage}/{module}/dto/request/{EntityName}SearchRequest.java
```

Repository update:

```text
src/main/java/{basePackage}/{module}/repository/{EntityName}Repository.java
```

## Specification Philosophy

Use specifications when filtering depends on optional request fields.

Examples:

* Keyword search
* Multiple optional fields
* Date ranges
* Enum filters
* Tenant-aware list screens
* Admin review screens

Avoid building dynamic predicates inside controllers.

Avoid spreading query rules throughout services.

## Repository Rules

Repository must extend:

```java
JpaSpecificationExecutor<EntityName>
```

Example:

```java
public interface UserRepository
        extends JpaRepository<User, UUID>,
                JpaSpecificationExecutor<User> {
}
```

Keep repository methods for simple derived queries.

Use specifications for complex filters.

## Class Rules

Generate a final utility class.

Example:

```java
public final class UserSpecification {

    private UserSpecification() {
    }
}
```

Specification classes must not be Spring services unless project conventions require injectable query helpers.

## Main Search Method

Generate a main factory method.

Example:

```java
public static Specification<User> search(
        UserSearchRequest request,
        UUID tenantId) {

    return Specification
            .where(notDeleted())
            .and(belongsToTenant(tenantId))
            .and(nameContains(request.getName()))
            .and(emailContains(request.getEmail()))
            .and(statusEquals(request.getStatus()));
}
```

## Soft Delete Rules

Every specification must include:

```text
deletedAt is null
```

Example:

```java
private static Specification<User> notDeleted() {

    return (root, query, criteriaBuilder) ->
            criteriaBuilder.isNull(
                root.get("deletedAt")
            );
}
```

## Multi-Tenant Rules

Tenant-aware specifications must include tenant filtering.

Example:

```java
private static Specification<User> belongsToTenant(
        UUID tenantId) {

    return (root, query, criteriaBuilder) ->
            criteriaBuilder.equal(
                root.get("tenantId"),
                tenantId
            );
}
```

Do not use a tenant id supplied by ordinary clients.

The service must pass the current tenant from:

```java
CurrentTenantProvider
```

## Optional Filter Rules

Optional filters should return `null` when absent.

Spring Data specifications ignore null composed predicates.

Example:

```java
private static Specification<User> statusEquals(
        UserStatus status) {

    if (status == null) {
        return null;
    }

    return (root, query, criteriaBuilder) ->
            criteriaBuilder.equal(
                root.get("status"),
                status
            );
}
```

## String Filter Rules

String filters should:

* Trim input
* Ignore blank values
* Use lowercase comparison when case-insensitive search is required
* Avoid leading wildcard searches on very large datasets unless accepted

Example:

```java
private static Specification<User> nameContains(
        String name) {

    if (name == null || name.isBlank()) {
        return null;
    }

    String pattern =
        "%" + name.trim().toLowerCase() + "%";

    return (root, query, criteriaBuilder) ->
            criteriaBuilder.like(
                criteriaBuilder.lower(root.get("name")),
                pattern
            );
}
```

## Date Range Rules

Date range filters should support:

```java
createdFrom
createdTo
```

Example:

```java
private static Specification<User> createdAfter(
        LocalDateTime createdFrom) {

    if (createdFrom == null) {
        return null;
    }

    return (root, query, criteriaBuilder) ->
            criteriaBuilder.greaterThanOrEqualTo(
                root.get("createdAt"),
                createdFrom
            );
}
```

Validate invalid ranges before executing the query.

## Join Rules

Use joins only when required.

Example:

```java
Join<Order, Customer> customer =
    root.join("customer");
```

Avoid deep joins that cross module ownership boundaries.

Cross-module filtering should use service contracts, read models, or integration projections when appropriate.

## Service Usage

Example:

```java
UUID tenantId =
    currentTenantProvider.getCurrentTenantId();

Specification<User> specification =
    UserSpecification.search(
        request,
        tenantId
    );

Page<User> page =
    userRepository.findAll(
        specification,
        pageable
    );
```

## Security Rules

Specifications must not:

* Check permissions
* Parse JWT
* Read SecurityContext
* Know role names
* Throw authorization exceptions

Permission checks belong in controllers.

Ownership context is supplied by services.

## DTO Rules

Specifications may consume request DTO values.

They must not return DTOs.

Mapping belongs to mappers and services.

## Performance Rules

Review filters for:

* Index support
* Tenant id filtering
* Soft delete filtering
* Large text wildcard scans
* Join cardinality
* Sorting columns

Add Flyway indexes when search fields are frequently queried.

## Example Input

```text
Create filter specification for User.

Filters:

name contains
email contains
status equals
createdFrom
createdTo
```

## Example Output

```text
UserSpecification.java
UserRepository extends JpaSpecificationExecutor<User>
UserSearchRequest.java
Service search method uses specification
```

## AI Agent Rules

Agents must:

* Generate specifications in the repository specification package
* Extend repositories with `JpaSpecificationExecutor`
* Include soft-delete predicate
* Include tenant predicate by default for tenant-owned entities
* Use request DTOs for filters
* Keep controllers free of query construction
* Keep services focused on orchestration
* Avoid security checks in specifications
* Recommend Flyway indexes for frequent filters
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated specifications must not:

* Expose entities through APIs
* Access repositories
* Inject services
* Parse JWT tokens
* Read SecurityContext directly
* Hardcode tenant ids
* Implement business authorization
* Cross module boundaries through entity joins
* Ignore soft delete

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Specification class exists
* Repository extends `JpaSpecificationExecutor`
* Search request DTO exists when needed
* Soft delete predicate exists
* Tenant predicate exists when required
* Optional filters handle null values
* String filters handle blank values
* Date ranges are validated
* Controller does not build predicates
* Service passes tenant context
* DTOs are returned by API
* Entities are not exposed
* Frequent filters have index recommendations
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

