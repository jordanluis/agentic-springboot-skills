---
name: create-aop-auditing
description: Generate centralized Spring AOP auditing infrastructure for createdBy, updatedBy, deletedBy, soft delete metadata, and tenant-aware audit behavior following the jordanluis Enterprise Architecture.
---

# Skill: Create AOP Auditing

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate centralized auditing infrastructure using Spring AOP.

Auditing is a cross-cutting concern and must be separated from business logic.

Services should not repeatedly populate:

* createdBy
* updatedBy
* deletedBy

throughout the codebase.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/AUDITING.md
* architecture/SECURITY.md
* architecture/MODULES.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/common/aop
```

## Required Components

Generate:

```text
AuditableCreate
AuditableUpdate
AuditableDelete
AuditingAspect
```

Optional:

```text
AuditContext
AuditMetadata
```

## Auditing Philosophy

Business logic should not contain repetitive audit assignments.

Bad:

```java
entity.setCreatedBy(
    currentUserProvider.getCurrentUserId()
);
```

inside every service.

Good:

```text
AOP automatically populates audit metadata.
```

## Supported Audit Fields

Audit fields come from:

```java
BaseEntity
```

Available fields:

```java
createdAt
updatedAt
deletedAt

createdBy
updatedBy
deletedBy
```

## Annotation Rules

Generate:

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface AuditableCreate {
}
```

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface AuditableUpdate {
}
```

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface AuditableDelete {
}
```

## Aspect Rules

Generate:

```java
@Aspect
@Component
@RequiredArgsConstructor
@Slf4j
public class AuditingAspect {
}
```

## Dependencies

Use:

```java
CurrentUserProvider
```

Example:

```java
private final CurrentUserProvider currentUserProvider;
```

Never use:

```java
SecurityContextHolder
```

directly.

## Create Auditing

Methods marked:

```java
@AuditableCreate
```

should populate:

```java
createdBy
```

when applicable.

Example:

```java
entity.setCreatedBy(
    currentUserProvider.getCurrentUserId()
);
```

## Update Auditing

Methods marked:

```java
@AuditableUpdate
```

should populate:

```java
updatedBy
```

Example:

```java
entity.setUpdatedBy(
    currentUserProvider.getCurrentUserId()
);
```

## Delete Auditing

Methods marked:

```java
@AuditableDelete
```

should populate:

```java
deletedBy
deletedAt
```

Example:

```java
entity.setDeletedAt(
    LocalDateTime.now()
);

entity.setDeletedBy(
    currentUserProvider.getCurrentUserId()
);
```

## Around Advice

Preferred advice:

```java
@Around(...)
```

Example:

```java
@Around(
    "@annotation(AuditableCreate)"
)
public Object auditCreate(
        ProceedingJoinPoint joinPoint)
        throws Throwable {

    Object result =
        joinPoint.proceed();

    return result;
}
```

## Entity Detection Rules

The aspect may inspect:

```java
BaseEntity
```

arguments.

Example:

```java
for (Object arg : joinPoint.getArgs()) {

    if (arg instanceof BaseEntity entity) {

        entity.setCreatedBy(
            currentUserProvider.getCurrentUserId()
        );
    }
}
```

## Service Rules

Recommended usage:

```java
@AuditableCreate
@Transactional
public UserResponse create(
        CreateUserRequest request) {
}
```

```java
@AuditableUpdate
@Transactional
public UserResponse update(
        UUID id,
        UpdateUserRequest request) {
}
```

```java
@AuditableDelete
@Transactional
public void delete(
        UUID id) {
}
```

## Failure Rules

If no authenticated user exists:

Preferred behavior:

```text
Skip user assignment
```

and continue.

Avoid unexpected failures during:

```text
batch jobs
scheduled jobs
system tasks
```

## Logging Rules

Audit infrastructure may log:

```text
entity type
operation
user id
tenant id
```

Never log:

```text
passwords
jwt
tokens
secrets
```

## Multi-Tenant Rules

If available include:

```text
tenantId
```

within audit metadata.

Example:

```text
tenantId=...
userId=...
operation=CREATE
```

## Soft Delete Rules

Auditing must support:

```text
soft delete
```

Do not perform:

```java
repository.delete(...)
```

automatically.

The aspect only manages audit metadata.

Business services still decide whether deletion occurs.

## Responsibilities

Auditing aspect:

```text
createdBy
updatedBy
deletedBy
```

Business services:

```text
business validation
ownership validation
repository operations
transactions
```

## Restrictions

Auditing aspect must not:

* Execute business logic
* Query repositories
* Validate permissions
* Parse JWTs
* Change business data

## Example Input

```text
Create centralized audit infrastructure using AOP.
```

## Example Output

```text
common/aop

AuditableCreate
AuditableUpdate
AuditableDelete
AuditingAspect
```

## Quality Checklist

Before finishing verify:

* @Aspect exists
* AuditableCreate exists
* AuditableUpdate exists
* AuditableDelete exists
* CurrentUserProvider is used
* SecurityContextHolder is not used directly
* Audit fields are populated correctly
* Soft delete is supported
* Multi-tenant support exists
* Sensitive data is not logged
* Business logic remains outside the aspect
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

