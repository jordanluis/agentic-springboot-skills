---
name: create-unit-test
description: Generate fast JUnit 5, Mockito, and AssertJ unit tests for service business logic, validation failures, not-found paths, ownership checks, soft delete, and no infrastructure dependencies.
---

# Skill: Create Unit Test

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready unit tests following the jordanluis Enterprise Architecture.

Unit tests verify isolated business logic without requiring:

* HTTP
* Database
* Spring Context
* External Services

Unit tests must be fast, deterministic, and easy to maintain.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/test/java/{basePackage}/{module}
```

## Testing Philosophy

Unit tests validate:

```text
Class
 ↓
Method
 ↓
Business Logic
```

without involving infrastructure.

## Required Dependencies

Use:

```text
JUnit 5
Mockito
AssertJ
```

Preferred stack:

```text
JUnit Jupiter
Mockito Extension
AssertJ
```

## Required Annotations

Generate:

```java
@ExtendWith(MockitoExtension.class)
```

Example:

```java
@ExtendWith(MockitoExtension.class)
class UserServiceTest {
}
```

## Naming Rules

Examples:

```text
UserServiceTest
InventoryServiceTest
InvoiceServiceTest
```

Avoid:

```text
TestUser
UserTests
```

## Test Structure

Use:

```java
// given

// when

// then
```

sections.

## Subject Under Test

Use:

```java
@InjectMocks
```

Example:

```java
@InjectMocks
private UserServiceImpl userService;
```

## Dependency Mocks

Use:

```java
@Mock
```

Example:

```java
@Mock
private UserRepository userRepository;

@Mock
private UserMapper userMapper;
```

## Assertion Rules

Preferred:

```java
assertThat(...)
```

Example:

```java
assertThat(response)
    .isNotNull();
```

Avoid:

```java
assertTrue(...)
```

when AssertJ provides a better alternative.

## Repository Rules

Repositories must be mocked.

Example:

```java
when(
    userRepository.findById(...)
).thenReturn(...);
```

Unit tests must not use:

```text
Database
JpaRepository
Testcontainers
```

## Service Testing Rules

Services are the primary unit-test target.

Generate tests for:

```text
Create
Read
Update
Delete
Business Validation
Ownership Validation
```

## Create Tests

Generate:

```java
@Test
void shouldCreateUser() {
}
```

Example validations:

```text
Success
Duplicate Email
Invalid Input
```

## Read Tests

Generate:

```java
@Test
void shouldFindUserById() {
}
```

and:

```java
@Test
void shouldThrowWhenUserNotFound() {
}
```

## Update Tests

Generate:

```java
@Test
void shouldUpdateUser() {
}
```

and:

```java
@Test
void shouldThrowWhenUpdatingMissingUser() {
}
```

## Delete Tests

Generate:

```java
@Test
void shouldSoftDeleteUser() {
}
```

Verify:

```java
deletedAt
deletedBy
```

when applicable.

## Validation Tests

Generate tests for:

```text
BusinessException
ValidationException
```

Example:

```java
@Test
void shouldRejectDuplicateEmail() {
}
```

## Resource Not Found Tests

Verify:

```java
ResourceNotFoundException
```

Example:

```java
@Test
void shouldThrowResourceNotFound() {
}
```

## Ownership Tests

For tenant-aware modules generate:

```java
@Test
void shouldRejectCrossTenantAccess() {
}
```

Expected:

```java
TenantAccessDeniedException
```

## Security Rules

Services must use:

```java
CurrentUserProvider
CurrentTenantProvider
```

Mock them.

Example:

```java
when(
    currentTenantProvider.getCurrentTenantId()
).thenReturn(tenantId);
```

## Mapper Rules

Mock mappers.

Example:

```java
when(
    userMapper.toResponse(...)
).thenReturn(response);
```

Unit tests should not validate mapper internals.

Mapper behavior belongs to mapper tests.

## Exception Verification

Preferred:

```java
assertThatThrownBy(...)
```

Example:

```java
assertThatThrownBy(
    () -> userService.findById(id)
)
.isInstanceOf(
    ResourceNotFoundException.class
);
```

## Interaction Verification

Verify repository calls.

Example:

```java
verify(
    userRepository
).save(entity);
```

## No Spring Context

Unit tests must not use:

```java
@SpringBootTest
```

or:

```java
@Autowired
```

## No Infrastructure

Avoid:

```text
Database
Kafka
RabbitMQ
HTTP
Redis
File System
```

inside unit tests.

## Test Coverage

Generate tests for:

```text
Happy Path
Validation Failure
Not Found
Business Rule Failure
Tenant Failure
```

## Example Input

```text
Generate unit tests for UserService.
```

## Example Output

```text
UserServiceTest

shouldCreateUser
shouldFindUser
shouldThrowWhenUserNotFound
shouldUpdateUser
shouldDeleteUser
shouldRejectDuplicateEmail
shouldRejectCrossTenantAccess
```

## AI Agent Rules

Agents must:

* Mock repositories
* Mock mappers
* Mock providers
* Test business logic
* Test validation
* Test exceptions
* Avoid infrastructure

## Quality Checklist

Before finishing verify:

* MockitoExtension exists
* @InjectMocks exists
* Dependencies are mocked
* AssertJ is used
* Happy path exists
* Failure path exists
* Not found path exists
* Validation path exists
* Tenant path exists
* No SpringBootTest exists
* No database exists
* No infrastructure exists
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

