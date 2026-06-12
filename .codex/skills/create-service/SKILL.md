---
name: create-service
description: Generate service interfaces and implementations with business logic, transaction boundaries, validation, repository orchestration, DTO mapping, tenant ownership, and no security/JWT leakage.
---

# Skill: Create Service

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready service interfaces and implementations following the jordanluis Enterprise Architecture.

Services contain business logic, orchestration, validation, transaction boundaries, and module contracts.

Services are the heart of the application.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Interface:

```text
src/main/java/{basePackage}/{module}/service/{EntityName}Service.java
```

Implementation:

```text
src/main/java/{basePackage}/{module}/service/impl/{EntityName}ServiceImpl.java
```

## Service Rules

Every service must have:

```text
Interface
Implementation
```

Example:

```text
UserService
UserServiceImpl
```

Never generate implementation-only services.

## Responsibilities

Services are responsible for:

* Business logic
* Transactions
* Validation requiring persistence
* Repository orchestration
* Cross-module orchestration
* DTO mapping orchestration
* Ownership validation
* Soft delete execution

Services are not responsible for:

* HTTP handling
* JWT parsing
* Permission checks
* Request validation annotations
* Direct controller concerns

## Interface Rules

Interfaces define module contracts.

Example:

```java
public interface UserService {

    UserResponse create(CreateUserRequest request);

    UserResponse update(UUID id, UpdateUserRequest request);

    UserResponse findById(UUID id);

    void delete(UUID id);
}
```

## Implementation Rules

Implementations must use:

```java
@Service
@RequiredArgsConstructor
@Transactional
```

Example:

```java
@Service
@RequiredArgsConstructor
@Transactional
public class UserServiceImpl implements UserService {
}
```

## Dependency Injection Rules

Use constructor injection only.

Example:

```java
@RequiredArgsConstructor
public class UserServiceImpl {

    private final UserRepository userRepository;
}
```

Never use:

```java
@Autowired
```

## Transaction Rules

Write operations:

```java
@Transactional
```

Read operations:

```java
@Transactional(readOnly = true)
```

Example:

```java
@Override
@Transactional(readOnly = true)
public UserResponse findById(UUID id) {
}
```

## Repository Rules

Services may access repositories.

Controllers may not.

Example:

```text
Controller
 ↓
Service
 ↓
Repository
```

## DTO Rules

Services work with DTOs.

Good:

```java
UserResponse create(CreateUserRequest request);
```

Avoid exposing entities.

Bad:

```java
User create(User user);
```

## Validation Rules

Persistence-dependent validation belongs in services.

Examples:

```java
if (userRepository.existsByEmailAndDeletedAtIsNull(
        request.getEmail())) {

    throw new BusinessException(
        "Email already exists"
    );
}
```

## Ownership Rules

Ownership validation belongs in services.

Example:

```java
if (!entity.getTenantId().equals(
        currentTenantProvider.getCurrentTenantId())) {

    throw new TenantAccessDeniedException();
}
```

## Security Rules

Services must not:

* Parse JWT
* Read SecurityContext directly
* Check permissions
* Use @PreAuthorize

Permission checks belong in controllers.

## Current User Rules

Use abstractions.

Example:

```java
private final CurrentUserProvider currentUserProvider;
```

Never:

```java
SecurityContextHolder
```

inside business code.

## Current Tenant Rules

Use:

```java
private final CurrentTenantProvider currentTenantProvider;
```

Never parse tenant information directly.

## Mapper Rules

Services may call mappers.

Example:

```java
UserResponse response =
    userMapper.toResponse(entity);
```

Mapping logic should remain isolated.

## Exception Rules

Throw explicit business exceptions.

Example:

```java
throw new ResourceNotFoundException(
    "User not found"
);
```

Avoid generic exceptions.

## Soft Delete Rules

Prefer soft delete.

Example:

```java
entity.setDeletedAt(LocalDateTime.now());

entity.setDeletedBy(
    currentUserProvider.getCurrentUserId()
);

userRepository.save(entity);
```

Avoid physical deletion.

## Cross Module Rules

Cross-module communication must happen through contracts.

Good:

```java
private final UserLookupService userLookupService;
```

Avoid:

```java
private final UserRepository userRepository;
```

inside another module.

## Create Operation Example

```java
@Override
public UserResponse create(
        CreateUserRequest request) {

    if (userRepository.existsByEmailAndDeletedAtIsNull(
            request.getEmail())) {

        throw new BusinessException(
            "Email already exists"
        );
    }

    User entity = userMapper.toEntity(request);

    entity = userRepository.save(entity);

    return userMapper.toResponse(entity);
}
```

## Read Operation Example

```java
@Override
@Transactional(readOnly = true)
public UserResponse findById(UUID id) {

    User entity = userRepository
            .findByIdAndDeletedAtIsNull(id)
            .orElseThrow(
                () -> new ResourceNotFoundException(
                    "User not found"
                )
            );

    return userMapper.toResponse(entity);
}
```

## Update Operation Example

```java
@Override
public UserResponse update(
        UUID id,
        UpdateUserRequest request) {

    User entity = userRepository
            .findByIdAndDeletedAtIsNull(id)
            .orElseThrow(
                () -> new ResourceNotFoundException(
                    "User not found"
                )
            );

    userMapper.updateEntity(
        entity,
        request
    );

    entity = userRepository.save(entity);

    return userMapper.toResponse(entity);
}
```

## Delete Operation Example

```java
@Override
public void delete(UUID id) {

    User entity = userRepository
            .findByIdAndDeletedAtIsNull(id)
            .orElseThrow(
                () -> new ResourceNotFoundException(
                    "User not found"
                )
            );

    entity.setDeletedAt(
        LocalDateTime.now()
    );

    entity.setDeletedBy(
        currentUserProvider.getCurrentUserId()
    );

    userRepository.save(entity);
}
```

## Multi-Tenant Rules

Services must respect tenant boundaries.

Tenant validation belongs in services.

Controllers should not implement tenant ownership logic.

## Heavy Operations Rules

Services should identify extractable workloads.

Examples:

* Reports
* Imports
* Exports
* Billing jobs
* Notifications

Recommend:

```text
Kafka
Background Workers
Dedicated Module
Future Microservice
```

when appropriate.

## Example Input

```text
Create service for User entity.
```

## Example Output

```text
UserService.java
UserServiceImpl.java
```

with:

```text
Create
Update
FindById
Delete
```

operations.

## Quality Checklist

Before finishing verify:

* Interface exists
* Implementation exists
* @Service exists
* @RequiredArgsConstructor exists
* Transactions exist
* Controllers are not referenced
* DTOs are used
* Entities are not exposed
* Repository access is valid
* Ownership validation is in services
* Permissions are not checked in services
* JWT is not parsed
* SecurityContext is not used directly
* Soft delete is respected
* Multi-tenant rules are respected
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

