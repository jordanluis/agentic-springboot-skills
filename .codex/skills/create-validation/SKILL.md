---
name: create-validation
description: Generate layered validation with Jakarta DTO annotations, @Valid controllers, service business validation, reusable validators, tenant-scoped uniqueness, database constraints, and explicit exceptions.
---

# Skill: Create Validation

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready validation rules following the jordanluis Enterprise Architecture.

Validation protects API contracts, enforces business invariants, preserves tenant boundaries, and keeps invalid state out of persistence.

Validation must be layered.

Request validation belongs in DTOs and controllers.

Business validation belongs in services.

Persistence-dependent validation belongs in services or validators.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-dto/skill.md
* skills/create-service/skill.md
* skills/create-controller/skill.md
* skills/create-exception/skill.md
* skills/create-global-exception-handler/skill.md

## Output Location

Request DTO validation:

```text
src/main/java/{basePackage}/{module}/dto/request
```

Module validators:

```text
src/main/java/{basePackage}/{module}/validator
```

Common validators:

```text
src/main/java/{basePackage}/common/validation
```

Exception handling:

```text
src/main/java/{basePackage}/common/exception
```

## Validation Philosophy

Use the right layer.

DTOs validate input shape.

Controllers trigger validation.

Services validate business rules.

Repositories enforce persistence constraints.

Flyway defines database constraints.

## DTO Validation Rules

Use Jakarta validation annotations.

Examples:

```java
@NotBlank
@Size(max = 120)
private String name;
```

```java
@NotNull
private UUID roleId;
```

```java
@Email
@Size(max = 255)
private String email;
```

Use:

```java
jakarta.validation.constraints.*
```

not legacy `javax.validation`.

## Controller Validation Rules

Controllers must use:

```java
@Valid
```

Example:

```java
public UserResponse create(
        @Valid
        @RequestBody
        CreateUserRequest request) {
}
```

Controllers must not contain business validation logic.

## Service Validation Rules

Services validate:

* Uniqueness
* State transitions
* Tenant ownership
* Business invariants
* Persistence-dependent rules
* Cross-aggregate rules through service contracts

Example:

```java
if (userRepository.existsByEmailAndTenantIdAndDeletedAtIsNull(
        request.getEmail(),
        tenantId)) {

    throw new BusinessException(
        "Email already exists"
    );
}
```

## Validator Class Rules

Generate validators when validation becomes reusable or complex.

Example:

```java
@Component
@RequiredArgsConstructor
public class UserValidator {

    private final UserRepository userRepository;

    public void validateEmailIsUnique(
            String email,
            UUID tenantId) {
    }
}
```

Validators may access repositories when validation depends on persistence.

Controllers must not access validators directly unless validating API-only constraints.

## Business Exception Rules

Use explicit exceptions.

Examples:

```java
BusinessException
ValidationException
TenantAccessDeniedException
```

Avoid:

```java
RuntimeException
IllegalArgumentException
```

for business validation failures unless project conventions require them.

## Database Constraint Rules

Validation must be backed by database constraints for critical invariants.

Examples:

```text
not null
unique
foreign key
check constraint
```

Use Flyway migrations for constraints.

Do not rely only on application validation for uniqueness.

## Multi-Tenant Validation Rules

Uniqueness should be tenant-scoped by default.

Good:

```text
unique (tenant_id, email)
```

Avoid global uniqueness unless explicitly required.

Services must validate tenant ownership before updates and deletes.

## State Transition Rules

Use enums for controlled states.

Example:

```java
public enum InvoiceStatus {
    DRAFT,
    APPROVED,
    CANCELLED
}
```

Validate allowed transitions in services or validators.

Example:

```java
if (invoice.getStatus() != InvoiceStatus.DRAFT) {
    throw new BusinessException(
        "Only draft invoices can be approved"
    );
}
```

## Date Range Rules

Validate date ranges.

Example:

```text
from <= to
```

Use:

```java
LocalDate
LocalDateTime
```

according to domain meaning.

## Monetary Validation Rules

Use:

```java
BigDecimal
```

for money.

Use:

```java
@Positive
@PositiveOrZero
@Digits
```

when applicable.

Never use `double` or `float` for monetary values.

## Collection Validation Rules

Validate collection size.

Example:

```java
@NotEmpty
@Size(max = 100)
private List<UUID> permissionIds;
```

Avoid unbounded batch request sizes.

## Error Mapping Rules

GlobalExceptionHandler must map:

```text
MethodArgumentNotValidException
ConstraintViolationException
ValidationException
BusinessException
```

to consistent error responses.

## Security Rules

Validation must not replace authorization.

Permission checks belong in controllers.

Ownership validation belongs in services.

Do not parse JWT in validators.

Use providers:

```java
CurrentTenantProvider
CurrentUserProvider
```

when needed.

## Testing Rules

Generate tests for:

* DTO validation
* Business validation
* Uniqueness
* Tenant ownership
* Invalid state transition
* Invalid date range
* Global exception mapping
* Database constraint behavior when important

## Example Input

```text
Create validation for Invoice approval.
```

## Example Output

```text
ApproveInvoiceRequest validation annotations
InvoiceValidator
InvoiceServiceImpl validation calls
BusinessException usage
GlobalExceptionHandler mapping
Tests
```

## AI Agent Rules

Agents must:

* Use Jakarta validation
* Put request validation in DTOs
* Use `@Valid` in controllers
* Put business validation in services
* Use validators for reusable complex rules
* Back critical validation with database constraints
* Scope uniqueness by tenant by default
* Use explicit exceptions
* Avoid JWT parsing
* Test validation paths
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated validation must not:

* Put business validation in controllers
* Use legacy `javax.validation`
* Expose entities in validation responses
* Trust client tenant ids
* Use role names for validation
* Replace permission checks
* Ignore database constraints for critical uniqueness
* Use `double` for money
* Allow unbounded collections

## Quality Checklist

Before finishing verify:

* Full target path is correct
* DTO annotations exist
* Controllers use `@Valid`
* Business validation is in services
* Reusable validators exist when needed
* Explicit exceptions are used
* Tenant ownership is validated
* Tenant-scoped uniqueness is used
* Database constraints exist for critical rules
* Date ranges are validated
* Collection sizes are bounded
* Error mapping is consistent
* Tests cover validation failures
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

