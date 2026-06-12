---
name: create-search-endpoint
description: Generate DTO-driven search endpoints with SearchRequest DTOs, Pageable, PageResponse, specifications, tenant isolation, soft-delete filtering, sorting, and read permissions.
---

# Skill: Create Search Endpoint

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready search endpoints following the jordanluis Enterprise Architecture.

Search endpoints allow clients to query tenant-owned resources using explicit DTOs, pagination, filtering, sorting, permissions, and soft-delete aware persistence.

Search must be implemented as an enterprise API capability.

It must not become ad hoc controller logic.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-controller/skill.md
* skills/create-service/skill.md
* skills/create-dto/skill.md
* skills/create-repository/skill.md
* skills/create-pagination/skill.md
* skills/create-filter-specification/skill.md

## Output Location

Controller endpoint:

```text
src/main/java/{basePackage}/{module}/controller/{EntityName}Controller.java
```

Search request:

```text
src/main/java/{basePackage}/{module}/dto/request/{EntityName}SearchRequest.java
```

Service contract:

```text
src/main/java/{basePackage}/{module}/service/{EntityName}Service.java
```

Service implementation:

```text
src/main/java/{basePackage}/{module}/service/impl/{EntityName}ServiceImpl.java
```

Optional specification:

```text
src/main/java/{basePackage}/{module}/repository/specification/{EntityName}Specification.java
```

## Search Philosophy

Search is read-only.

Search must:

* Use DTO request objects
* Return DTO response objects
* Support pagination
* Support sorting
* Respect tenant isolation
* Respect soft delete
* Enforce permissions at controller level
* Keep business rules in services
* Keep query construction outside controllers

## Endpoint Rules

Default endpoint:

```text
GET /search
```

Example:

```java
@GetMapping("/search")
@PreAuthorize("hasAuthority('users.read')")
public PageResponse<UserResponse> search(
        @Valid
        UserSearchRequest request,

        Pageable pageable) {

    return userService.search(
        request,
        pageable
    );
}
```

## Request DTO Rules

Generate a search request DTO.

Example:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserSearchRequest {

    @Size(max = 120)
    private String name;

    @Email
    @Size(max = 255)
    private String email;

    private UserStatus status;
}
```

Search request DTOs must not:

* Extend BaseEntity
* Contain JPA annotations
* Contain repository logic
* Contain service logic
* Expose tenant internals unless explicitly required

## Controller Rules

Controllers must:

* Use `@GetMapping("/search")`
* Use `@PreAuthorize`
* Use the read permission
* Accept a search request DTO
* Accept `Pageable`
* Return `PageResponse<T>` or project standard page wrapper
* Delegate to the service

Controllers must not:

* Build specifications
* Access repositories
* Validate tenant ownership
* Parse JWT
* Read SecurityContext directly
* Return entities

## Permission Rules

Search is a read operation.

Use:

```text
{module}.read
```

Example:

```java
@PreAuthorize("hasAuthority('users.read')")
```

When permission constants exist, use them.

Example:

```java
@PreAuthorize(
    "hasAuthority(T(com.jordanluis.users.constant.UsersPermissions).USERS_READ)"
)
```

## Service Rules

Service interface:

```java
PageResponse<UserResponse> search(
    UserSearchRequest request,
    Pageable pageable
);
```

Implementation:

```java
@Override
@Transactional(readOnly = true)
public PageResponse<UserResponse> search(
        UserSearchRequest request,
        Pageable pageable) {
}
```

Services must:

* Apply tenant ownership rules
* Apply soft-delete rules
* Orchestrate repository calls
* Map entities to response DTOs
* Return page responses

## Repository Rules

For simple search use derived queries.

Example:

```java
Page<User> findAllByTenantIdAndDeletedAtIsNull(
    UUID tenantId,
    Pageable pageable
);
```

For dynamic search use specifications.

Repository must extend:

```java
JpaSpecificationExecutor<User>
```

Example:

```java
public interface UserRepository
        extends JpaRepository<User, UUID>,
                JpaSpecificationExecutor<User> {
}
```

## Specification Rules

Use specifications for dynamic optional filters.

Example:

```java
Specification<User> specification =
    UserSpecification.search(
        request,
        tenantId
    );
```

Specifications must always include:

```text
deletedAt is null
```

For tenant-aware entities, specifications must include:

```text
tenantId equals current tenant
```

## Multi-Tenant Rules

Tenant-aware search must use:

```java
CurrentTenantProvider
```

Example:

```java
UUID tenantId =
    currentTenantProvider.getCurrentTenantId();
```

Do not accept tenant id from the client unless the endpoint is explicitly designed for platform administration.

## Soft Delete Rules

Search must exclude soft-deleted records.

Good:

```text
deletedAt is null
```

Bad:

```text
return all records
```

## Sorting Rules

Use Spring Data sorting through:

```java
Pageable
```

Do not create custom sort parameters unless project conventions require it.

Validate or restrict sortable fields when exposing sorting to public clients.

## Response Rules

Return:

```java
PageResponse<UserResponse>
```

or the project standard equivalent.

Never return:

```java
Page<User>
```

Entities must not cross the API boundary.

## Validation Rules

Search filters should validate:

* Maximum string length
* Enum values
* Date range order when applicable
* Numeric bounds when applicable

Example:

```java
@Size(max = 120)
private String name;
```

## Date Range Rules

If date ranges exist, use:

```java
LocalDate
LocalDateTime
```

Example fields:

```java
private LocalDateTime createdFrom;

private LocalDateTime createdTo;
```

Services or validators must ensure:

```text
createdFrom <= createdTo
```

## Example Input

```text
Create search endpoint for User.

Fields:

name
email
status
createdFrom
createdTo
```

## Example Output

```text
UserSearchRequest
UserController.search(...)
UserService.search(...)
UserServiceImpl.search(...)
UserSpecification.search(...)
```

## AI Agent Rules

Agents must:

* Read existing controller and service patterns first
* Generate a search request DTO
* Use `Pageable`
* Use `PageResponse<T>` when available
* Keep controllers thin
* Enforce read permission with `@PreAuthorize`
* Respect tenant isolation
* Exclude soft-deleted records
* Avoid exposing entities
* Prefer specifications for dynamic optional filters
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated search endpoints must not:

* Use POST for simple search unless filters are too complex for query parameters
* Accept raw entity objects
* Return JPA entities
* Inject repositories into controllers
* Hardcode tenant ids
* Parse JWT tokens
* Use role-based authorization
* Ignore soft delete
* Ignore pagination for large datasets

## Quality Checklist

Before finishing verify:

* Search endpoint exists
* Full target path is correct
* Request DTO exists
* Response DTO is used
* `Pageable` is used
* `PageResponse<T>` or equivalent is used
* Controller uses `@PreAuthorize`
* Controller uses read permission
* Controller delegates to service
* Service uses `@Transactional(readOnly = true)`
* Repository query is tenant-aware when required
* Soft delete is respected
* Specifications are used for dynamic filters
* No entities are exposed
* No repository is injected into controller
* No JWT parsing exists
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

