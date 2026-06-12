---
name: create-test-data-builder
description: Generate test data builders for entities, DTOs, events, and security fixtures with valid defaults, UUID identifiers, tenant support, deterministic time, and dependency-free test setup.
---

# Skill: Create Test Data Builder

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready test data builders following the jordanluis Enterprise Architecture.

Test data builders create readable, consistent, tenant-aware fixtures for unit tests, integration tests, controller tests, and repository tests.

Builders reduce noisy setup and keep tests focused on behavior.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-unit-test/skill.md
* skills/create-integration-test/skill.md
* skills/create-dto/skill.md
* skills/create-entity/skill.md
* skills/create-validation/skill.md

## Output Location

Test builders:

```text
src/test/java/{basePackage}/{module}/fixture
```

Common test builders:

```text
src/test/java/{basePackage}/common/fixture
```

Example:

```text
src/test/java/com/jordanluis/users/fixture/UserTestDataBuilder.java
```

## Builder Philosophy

Tests should reveal intent.

Bad:

```java
User user = new User();
user.setId(UUID.randomUUID());
user.setTenantId(UUID.randomUUID());
user.setEmail("john@test.com");
...
```

Good:

```java
User user =
    UserTestDataBuilder.aUser()
        .withTenantId(tenantId)
        .withEmail("john@test.com")
        .build();
```

## Builder Scope Rules

Generate builders for:

* Entities
* Request DTOs
* Response DTOs when useful
* Integration event DTOs
* Security principals
* Audit requests

Do not generate builders for every class automatically.

Focus on test setup complexity.

## Naming Rules

Examples:

```text
UserTestDataBuilder
CreateUserRequestBuilder
InvoiceTestDataBuilder
PaymentProcessedEventBuilder
```

Factory method examples:

```java
aUser()
anInvoice()
aCreateUserRequest()
```

## Entity Builder Rules

Entity builders may set:

* id
* tenantId
* business fields
* status
* audit fields when tests require them

Example:

```java
public class UserTestDataBuilder {

    private UUID id = UUID.randomUUID();

    private UUID tenantId = UUID.randomUUID();

    private String email = "user@test.com";

    private UserStatus status = UserStatus.ACTIVE;

    public static UserTestDataBuilder aUser() {
        return new UserTestDataBuilder();
    }

    public UserTestDataBuilder withTenantId(
            UUID tenantId) {

        this.tenantId = tenantId;
        return this;
    }

    public User build() {
    }
}
```

## DTO Builder Rules

Request builders should generate valid defaults.

Example:

```java
CreateUserRequest request =
    CreateUserRequestBuilder.aCreateUserRequest()
        .withEmail("john@test.com")
        .build();
```

Invalid tests should override only the invalid field.

Example:

```java
.withEmail("")
```

## Tenant Rules

Builders must support tenant-aware tests.

Include:

```java
withTenantId(UUID tenantId)
```

for tenant-owned entities and events.

Generate separate tenant ids for cross-tenant tests.

## UUID Rules

Use:

```java
UUID.randomUUID()
```

for defaults.

Allow overriding identifiers.

Do not use numeric ids.

## Time Rules

Use stable timestamps when tests need deterministic assertions.

Example:

```java
private LocalDateTime occurredAt =
    LocalDateTime.of(2026, 1, 1, 0, 0);
```

Avoid time-sensitive flaky tests.

## Validation Rules

Default builder values must be valid.

Invalid test cases should be explicit.

Example:

```java
shouldRejectBlankEmail
```

uses:

```java
.withEmail("")
```

## Persistence Rules

Builders should not save entities.

Repositories are used in test setup, not inside builders.

Good:

```java
userRepository.save(
    UserTestDataBuilder.aUser().build()
);
```

Bad:

```java
builder.persist()
```

unless the project intentionally uses fixture factories.

## Dependency Rules

Builders should be simple Java classes.

Avoid Spring components.

Do not inject repositories into builders.

## Security Test Rules

Generate security fixtures when needed.

Examples:

```text
AuthenticatedUserBuilder
JwtAuthenticationBuilder
SecurityContextTestFactory
```

Keep security test helpers in:

```text
src/test/java/{basePackage}/common/security
```

## Example Input

```text
Create test data builders for User.
```

## Example Output

```text
UserTestDataBuilder
CreateUserRequestBuilder
UpdateUserRequestBuilder
UserResponseBuilder
```

## AI Agent Rules

Agents must:

* Generate builders only in test sources
* Use valid defaults
* Use UUID identifiers
* Support tenant ids by default
* Keep builders dependency-free
* Avoid repositories inside builders
* Avoid Spring components for simple builders
* Make invalid tests override one field
* Keep setup readable
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated test data builders must not:

* Live in main source
* Persist data themselves by default
* Inject repositories
* Use numeric ids
* Generate invalid defaults
* Hide test intent
* Create shared mutable global state
* Depend on external infrastructure

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Builders are under `src/test/java`
* Valid defaults exist
* UUID identifiers are used
* Tenant id is supported
* Override methods are fluent
* Builders do not persist data
* Builders do not inject dependencies
* Invalid tests can override fields
* Time values are deterministic when needed
* Tests are more readable
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

