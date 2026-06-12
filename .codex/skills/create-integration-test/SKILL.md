---
name: create-integration-test
description: Generate Spring Boot integration tests using MockMvc, Testcontainers, PostgreSQL, security checks, tenant isolation, soft delete, validation, and real application flows.
---

# Skill: Create Integration Test

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready integration tests following the jordanluis Enterprise Architecture.

Integration tests verify that application components work together correctly.

The goal is to validate:

* Controllers
* Services
* Repositories
* Security
* Database integration
* Transactions

without mocking the entire application.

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

Integration tests validate:

```text
HTTP
 ↓
Controller
 ↓
Service
 ↓
Repository
 ↓
Database
```

Unit tests validate isolated behavior.

Integration tests validate real application behavior.

## Required Dependencies

Use:

```text
JUnit 5
Spring Boot Test
MockMvc
Testcontainers
AssertJ
```

Preferred database:

```text
PostgreSQL Testcontainer
```

## Required Annotations

Generate:

```java
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
```

Example:

```java
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
class UserControllerIT {
}
```

## Naming Rules

Use:

```text
EntityControllerIT
EntityServiceIT
```

Examples:

```text
UserControllerIT
InventoryControllerIT
InvoiceControllerIT
```

## Test Structure

Use:

```java
// given

// when

// then
```

sections.

## Controller Integration Tests

Generate tests for:

```text
Create
Find By Id
Update
Delete
```

Example:

```java
@Test
void shouldCreateUser() {
}
```

## HTTP Validation

Verify:

```text
200
201
400
401
403
404
```

when applicable.

Example:

```java
mockMvc.perform(...)
       .andExpect(
           status().isCreated()
       );
```

## JSON Assertions

Use:

```java
jsonPath(...)
```

Example:

```java
.andExpect(
    jsonPath("$.email")
        .value("john@test.com")
);
```

## Security Tests

Verify permissions.

Example:

```java
@Test
void shouldRejectWithoutPermission() {
}
```

Expected:

```text
403 Forbidden
```

## Authentication Tests

Verify:

```text
Unauthenticated Requests
```

Expected:

```text
401 Unauthorized
```

## Repository Integration Tests

Repository tests should verify:

```text
Persistence
Queries
Soft Delete
Tenant Filters
```

Example:

```java
@Test
void shouldFindByEmail() {
}
```

## Soft Delete Tests

Verify:

```java
deletedAt
deletedBy
```

behavior.

Example:

```java
@Test
void shouldIgnoreDeletedRecords() {
}
```

## Multi-Tenant Tests

Verify tenant isolation.

Example:

```java
@Test
void shouldNotAccessAnotherTenantData() {
}
```

Expected:

```text
403
```

or:

```text
Not Found
```

depending on project policy.

## Transaction Tests

Verify rollback behavior.

Example:

```java
@Test
void shouldRollbackTransactionOnFailure() {
}
```

## Testcontainers Rules

Preferred database:

```java
@PostgreSQLContainer
```

Example:

```java
static PostgreSQLContainer<?> postgres =
    new PostgreSQLContainer<>(
        "postgres:16"
    );
```

## Data Setup Rules

Prefer:

```java
repository.save(...)
```

for setup.

Avoid large SQL scripts unless necessary.

## Mocking Rules

Avoid mocking:

```text
Repository
Database
```

inside integration tests.

Use real infrastructure.

## Assertions

Preferred:

```java
assertThat(...)
```

from AssertJ.

Example:

```java
assertThat(user)
    .isNotNull();
```

## CRUD Test Coverage

Generate tests for:

```text
Create Success
Create Validation Failure

Read Success
Read Not Found

Update Success
Update Not Found

Delete Success
Delete Not Found
```

## Error Handling Tests

Verify:

```text
BusinessException
ValidationException
ResourceNotFoundException
```

are mapped correctly.

## Auditing Tests

Verify:

```text
createdAt
updatedAt
createdBy
updatedBy
```

when applicable.

## Example Input

```text
Generate integration tests for User CRUD.
```

## Example Output

```text
UserControllerIT

shouldCreateUser
shouldFindUser
shouldUpdateUser
shouldDeleteUser
shouldRejectWithoutPermission
shouldReturnNotFound
```

## AI Agent Rules

Agents must:

* Test real application flows
* Use MockMvc
* Use Testcontainers
* Verify permissions
* Verify soft delete
* Verify tenant isolation
* Verify validation errors
* Avoid excessive mocking

## Quality Checklist

Before finishing verify:

* @SpringBootTest exists
* MockMvc exists
* Testcontainers exists
* CRUD scenarios exist
* Validation tests exist
* Security tests exist
* Tenant tests exist
* Soft delete tests exist
* Error tests exist
* AssertJ is used
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

