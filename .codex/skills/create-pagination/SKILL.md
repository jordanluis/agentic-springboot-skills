---
name: create-pagination
description: Generate pagination support with PageResponse, Pageable endpoints, DTO mapping, tenant-aware repository queries, sorting, bounded page sizes, and soft-delete filtering.
---

# Skill: Create Pagination

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready pagination support following the jordanluis Enterprise Architecture.

Pagination protects APIs from unbounded result sets and provides a consistent response contract for list and search endpoints.

Pagination must be DTO-driven, tenant-aware, soft-delete aware, and ready for modular monolith or microservice deployment.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-controller/skill.md
* skills/create-service/skill.md
* skills/create-search-endpoint/skill.md
* skills/create-filter-specification/skill.md

## Output Location

Shared response wrapper:

```text
src/main/java/{basePackage}/common/dto/response/PageResponse.java
```

Optional pageable configuration:

```text
src/main/java/{basePackage}/common/config/PageableConfig.java
```

List or search endpoint updates:

```text
src/main/java/{basePackage}/{module}/controller/{EntityName}Controller.java
```

Service contract updates:

```text
src/main/java/{basePackage}/{module}/service/{EntityName}Service.java
```

Service implementation updates:

```text
src/main/java/{basePackage}/{module}/service/impl/{EntityName}ServiceImpl.java
```

## Pagination Philosophy

Any endpoint returning multiple records must be pageable by default.

Unbounded list endpoints are not enterprise-safe.

Pagination must:

* Use Spring Data `Pageable`
* Return response DTOs
* Use a consistent wrapper
* Include metadata
* Support sorting
* Respect soft delete
* Respect tenant isolation

## PageResponse Rules

Generate a reusable page response when it does not already exist.

Example:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PageResponse<T> {

    private List<T> content;

    private int page;

    private int size;

    private long totalElements;

    private int totalPages;

    private boolean first;

    private boolean last;
}
```

## Mapping Rules

Convert Spring Data pages into `PageResponse<T>`.

Example:

```java
Page<User> page =
    userRepository.findAllByTenantIdAndDeletedAtIsNull(
        tenantId,
        pageable
    );

List<UserResponse> content =
    page.getContent()
        .stream()
        .map(userMapper::toResponse)
        .toList();

return PageResponse.<UserResponse>builder()
        .content(content)
        .page(page.getNumber())
        .size(page.getSize())
        .totalElements(page.getTotalElements())
        .totalPages(page.getTotalPages())
        .first(page.isFirst())
        .last(page.isLast())
        .build();
```

## Controller Rules

Controllers should accept:

```java
Pageable pageable
```

Example:

```java
@GetMapping
@PreAuthorize("hasAuthority('users.read')")
public PageResponse<UserResponse> findAll(
        Pageable pageable) {

    return userService.findAll(pageable);
}
```

Controllers must not:

* Build page responses manually
* Query repositories
* Return `Page<Entity>`
* Contain tenant logic
* Contain business filtering rules

## Service Rules

Service interface:

```java
PageResponse<UserResponse> findAll(Pageable pageable);
```

Service implementation:

```java
@Override
@Transactional(readOnly = true)
public PageResponse<UserResponse> findAll(
        Pageable pageable) {
}
```

Services must:

* Apply tenant context
* Query soft-delete aware methods
* Map entities to DTOs
* Build `PageResponse<T>`
* Validate page size when needed

## Repository Rules

Repositories must support `Pageable`.

Example:

```java
Page<User> findAllByTenantIdAndDeletedAtIsNull(
    UUID tenantId,
    Pageable pageable
);
```

Non-tenant example:

```java
Page<User> findAllByDeletedAtIsNull(
    Pageable pageable
);
```

## Sorting Rules

Use Spring Data sorting through `Pageable`.

Example request:

```text
GET /api/v1/users?page=0&size=20&sort=createdAt,desc
```

Sort fields must be reviewed for:

* Valid entity properties
* Indexed columns when datasets are large
* Sensitive or internal fields
* Tenant-safe behavior

## Default Size Rules

Recommended defaults:

```text
defaultPage = 0
defaultSize = 20
maxSize = 100
```

Avoid allowing clients to request unlimited records.

## Pageable Config Rules

When project conventions require centralized configuration, generate:

```java
@Configuration
public class PageableConfig {
}
```

Use framework-supported configuration where possible.

Do not create custom parsing unless necessary.

## Multi-Tenant Rules

Tenant-aware pages must filter by:

```text
current tenant id
```

Use:

```java
CurrentTenantProvider
```

Do not accept tenant id from ordinary clients for tenant-owned resources.

## Soft Delete Rules

Paged queries must exclude deleted records.

Good:

```java
findAllByTenantIdAndDeletedAtIsNull(...)
```

Bad:

```java
findAll(pageable)
```

unless the entity does not support soft delete.

## DTO Rules

Paged endpoints return response DTOs.

Good:

```java
PageResponse<UserResponse>
```

Bad:

```java
Page<User>
```

Entities must not be returned.

## Permission Rules

Paged list endpoints are read operations.

Use:

```text
{module}.read
```

Example:

```java
@PreAuthorize("hasAuthority('users.read')")
```

## Example Input

```text
Create pagination support for User list endpoint.
```

## Example Output

```text
PageResponse.java
UserController.findAll(Pageable pageable)
UserService.findAll(Pageable pageable)
UserServiceImpl.findAll(Pageable pageable)
UserRepository.findAllByTenantIdAndDeletedAtIsNull(...)
```

## AI Agent Rules

Agents must:

* Search for an existing `PageResponse` before generating a new one
* Use existing project response wrappers when available
* Use `Pageable`
* Return DTOs only
* Apply tenant boundaries in services
* Exclude soft-deleted records
* Use read permissions
* Keep controllers thin
* Avoid unbounded `findAll`
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated pagination must not:

* Return entities
* Expose repositories from controllers
* Use manual request parameter parsing when `Pageable` is sufficient
* Allow unlimited page sizes
* Ignore tenant isolation
* Ignore soft delete
* Use role-based authorization
* Parse JWT tokens

## Quality Checklist

Before finishing verify:

* Full target path is correct
* `PageResponse<T>` exists or project wrapper is reused
* Endpoint accepts `Pageable`
* Controller uses `@PreAuthorize`
* Controller delegates to service
* Service uses `@Transactional(readOnly = true)`
* Repository supports `Pageable`
* Tenant-aware query is used when required
* Soft delete is respected
* Response DTOs are returned
* Entities are not exposed
* Page metadata exists
* Sorting is supported
* Page size is bounded by convention
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

