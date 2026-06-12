# Enterprise Spring Boot Architecture

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

This document describes the architectural principles I follow when building enterprise Spring Boot applications and designing AI-assisted development workflows.

The goal is to generate Spring Boot code that is clean, secure, modular, maintainable, and ready to evolve from a modular monolith into microservices when needed.

## 1. Architectural Style

The default architecture is a modular monolith with clear service boundaries.

Each module must represent a business capability such as:

* Users
* Billing
* Inventory
* Orders
* Payments
* Notifications
* Reports

A module should be designed so that it can be extracted into an independent microservice in the future.

## 2. Core Principles

All generated code must follow these principles:

* Keep business logic in the service layer.
* Keep controllers thin.
* Never expose JPA entities directly through REST APIs.
* Use DTOs for request and response payloads.
* Use explicit permissions for secured endpoints.
* Use constants for endpoint paths.
* Use enums for controlled states.
* Prefer composition and clear boundaries.
* Avoid circular dependencies between modules.
* Keep cross-cutting concerns outside business logic.
* Design heavy operations so they can be isolated and scaled independently.

## 3. Package Structure

A module should follow this structure:

```text
{basePackage}.{module}
├── config
├── constant
├── controller
├── dto
│   ├── request
│   └── response
├── entity
├── enums
├── exception
├── mapper
├── repository
└── service
    └── impl
```

Example:

```text
com.jordanluis.billing
├── config
├── constant
├── controller
├── dto
│   ├── request
│   └── response
├── entity
├── enums
├── exception
├── mapper
├── repository
└── service
    └── impl
```

## 4. Entity Rules

All JPA entities must extend:

```java
com.jordanluis.common.entity.BaseEntity
```

The `BaseEntity` provides:

* UUID primary key
* createdAt
* updatedAt
* deletedAt
* createdBy
* updatedBy
* deletedBy

Entities must not redefine these fields.

Entities must not redefine:

* `id`
* `createdAt`
* `updatedAt`
* `deletedAt`
* `createdBy`
* `updatedBy`
* `deletedBy`

Entities must not implement auditing lifecycle methods if they already exist in `BaseEntity`.

Entities must:

* Use `@Entity`
* Use `@Table`
* Use `jakarta.persistence.*`
* Use `jakarta.validation.constraints.*` when needed
* Keep fields private
* Use explicit `@Column(name = "...")`
* Use `BigDecimal` for monetary values
* Use `LocalDateTime` for timestamps
* Use `LocalDate` for dates without time
* Use enums for statuses, types, categories, modes, and controlled values
* Avoid business logic unless explicitly required

## 5. Base Entity

The standard base entity is:

```java
package com.jordanluis.common.entity;

import jakarta.persistence.Column;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.MappedSuperclass;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.UUID;

@Getter
@Setter
@MappedSuperclass
public abstract class BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id", nullable = false, updatable = false)
    protected UUID id;

    @Column(name = "created_at", nullable = false, updatable = false)
    protected LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    protected LocalDateTime updatedAt;

    @Column(name = "deleted_at")
    protected LocalDateTime deletedAt;

    @Column(name = "created_by")
    protected UUID createdBy;

    @Column(name = "updated_by")
    protected UUID updatedBy;

    @Column(name = "deleted_by")
    protected UUID deletedBy;

    @PrePersist
    protected void onCreate() {

        LocalDateTime now = LocalDateTime.now();

        this.createdAt = now;
        this.updatedAt = now;
    }

    @PreUpdate
    protected void onUpdate() {

        this.updatedAt = LocalDateTime.now();
    }
}
```

## 6. DTO Rules

Controllers must never receive or return entities directly.

Use DTOs for:

* Create requests
* Update requests
* Search/filter requests
* API responses
* Summary responses
* Detail responses

Recommended DTO naming:

```text
CreateUserRequest
UpdateUserRequest
UserResponse
UserDetailResponse
UserSummaryResponse
```

DTOs must use validation annotations when required.

Example:

```java
@NotBlank
@Size(max = 120)
private String name;
```

## 7. Controller Rules

Controllers expose REST endpoints and must remain thin.

Controllers must:

* Use `@RestController`
* Use `@RequestMapping`
* Use path constants from application constants
* Use DTOs for requests and responses
* Use `@PreAuthorize` for secured operations
* Delegate business logic to services
* Avoid direct repository access
* Avoid business rules
* Avoid returning entities

Example:

```java
@RestController
@RequestMapping(ApplicationConfig.USERS_PATH)
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @PostMapping
    @PreAuthorize("hasAuthority('users.write')")
    public UserResponse create(@Valid @RequestBody CreateUserRequest request) {
        return userService.create(request);
    }
}
```

## 8. Endpoint Constants

Endpoint paths must be defined as public static constants.

Example:

```java
public final class ApplicationConfig {

    public static final String API_BASE_PATH = "/api/v1";
    public static final String USERS_PATH = API_BASE_PATH + "/users";
    public static final String BILLING_PATH = API_BASE_PATH + "/billing";

    private ApplicationConfig() {
    }
}
```

Controllers must not hardcode root endpoint paths.

## 9. Security Rules

Endpoint security is declared at controller level using `@PreAuthorize`.

Permissions must be explicit and authority-based.

Example:

```java
@PreAuthorize("hasAuthority('billing.write')")
```

Recommended permission format:

```text
{module}.{action}
```

Examples:

```text
users.read
users.write
users.delete
billing.read
billing.write
inventory.read
inventory.write
```

Security rules must be easy to extract and map to roles or policies.

## 10. Service Rules

Every service must have an interface and an implementation.

Example:

```text
UserService
UserServiceImpl
```

Service interfaces define the contract.

Service implementations contain:

* Business rules
* Transaction boundaries
* Validation that depends on persistence
* Orchestration between repositories and other services
* Domain-level decisions

Service implementations must use:

```java
@Service
@RequiredArgsConstructor
```

Use `@Transactional` at service implementation level or method level.

Read-only operations should use:

```java
@Transactional(readOnly = true)
```

Write operations should use:

```java
@Transactional
```

## 11. Repository Rules

Repositories must only handle persistence access.

Repositories must:

* Extend `JpaRepository<Entity, UUID>`
* Avoid business logic
* Use derived queries or explicit queries only when needed
* Respect soft delete when applicable

Example:

```java
public interface UserRepository extends JpaRepository<User, UUID> {

    boolean existsByEmailAndDeletedAtIsNull(String email);

    Optional<User> findByIdAndDeletedAtIsNull(UUID id);
}
```

## 12. Mapper Rules

Mapping between entities and DTOs must be isolated.

Mappers may be implemented using:

* Manual mapper classes
* MapStruct
* Static factory methods

Controllers must not perform mapping.

Repositories must not perform mapping.

Services may call mappers but should not contain repetitive mapping code.

## 13. Enum Rules

Enums must be used for controlled values such as:

* Status
* Type
* Category
* Mode
* Priority
* Source
* Channel

Do not use raw strings for domain states.

Example:

```java
public enum UserStatus {
    ACTIVE,
    INACTIVE,
    BLOCKED
}
```

Entities should persist enums using:

```java
@Enumerated(EnumType.STRING)
```

## 14. Soft Delete Rules

Physical deletion should be avoided by default.

Soft delete must use:

```java
deletedAt
deletedBy
```

from `BaseEntity`.

Delete operations should set soft delete fields instead of removing records physically.

Repositories should provide methods that exclude deleted records.

Example:

```java
findByIdAndDeletedAtIsNull
```

## 15. Auditing Rules

Audit fields are provided by `BaseEntity`.

The basic timestamp audit is handled by entity lifecycle methods.

User-based audit fields such as:

* createdBy
* updatedBy
* deletedBy

should be populated through infrastructure code, preferably AOP, interceptors, or a dedicated audit component.

Business services should not duplicate audit logic unless explicitly required.

## 16. AOP Rules

Cross-cutting concerns should be handled through AOP when appropriate.

Recommended AOP concerns:

* Logging
* Execution time measurement
* Auditing
* Security checks
* Permission validation
* Ownership validation
* Exception tracing

AOP must not hide core business rules.

AOP should be used for reusable technical concerns, not for business decisions that must be visible in the service layer.

## 17. Logging Rules

Logging should be consistent and centralized.

Recommended logging targets:

* Controller requests
* Service execution time
* Security decisions
* Failed validations
* Exceptions
* External integrations

Logs should avoid sensitive data such as:

* Passwords
* Tokens
* Secrets
* Credit card data
* Personal data unless explicitly allowed

## 18. Exception Handling

Exceptions must be centralized using a global exception handler.

Recommended class:

```text
GlobalExceptionHandler
```

Controllers should not contain repetitive try/catch blocks.

Business exceptions should be explicit.

Example:

```java
throw new ResourceNotFoundException("User not found");
```

## 19. API Response Rules

APIs should use consistent response structures.

Recommended response types:

```text
ApiResponse<T>
PageResponse<T>
ErrorResponse
```

For simple APIs, returning response DTOs directly is acceptable.

For enterprise APIs, prefer a consistent wrapper.

## 20. Modular Monolith to Microservices

Modules must be designed as future microservice boundaries.

A module should:

* Own its domain entities
* Own its repositories
* Own its services
* Own its DTOs
* Avoid leaking internal entities to other modules
* Communicate through service interfaces or integration contracts
* Keep heavy operations isolated

Operations that may become independent services include:

* Report generation
* Billing processing
* Payment processing
* Notification dispatching
* File processing
* Data imports
* Data exports
* Machine learning jobs

## 21. Agentic Development Rules

AI coding agents must follow this architecture before generating code.

Agents must:

* Read this document first
* Generate code that follows these rules
* Avoid introducing inconsistent patterns
* Ask for missing module, entity, or permission information
* Prefer explicit code over hidden magic
* Keep generated code production-oriented
* Avoid toy examples unless the user explicitly requests them

## 22. Quality Checklist

Before finishing any generated code, verify:

* Package names are correct
* Classes are in the right layer
* Controllers use DTOs
* Controllers use path constants
* Controllers use `@PreAuthorize`
* Services have interface and implementation
* Transactions are defined in services
* Entities extend `BaseEntity`
* Entities do not redefine inherited audit fields
* Repositories use UUID
* Enums are used for controlled values
* Soft delete is respected
* No business logic exists in controllers
* No repositories are injected into controllers
* No entities are exposed through REST APIs
* No sensitive data is logged
* Code compiles with Spring Boot 3+


---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 jordanluis@gmail.com