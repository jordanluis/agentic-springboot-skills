---
name: create-mapper
description: Generate entity-to-DTO mapper classes that isolate mapping logic from controllers, services, and repositories following the jordanluis Enterprise Architecture.
---

# Skill: Create Mapper

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready mappers following the jordanluis Enterprise Architecture.

Mappers are responsible for converting between:

* Entities
* Request DTOs
* Response DTOs

Mappers isolate transformation logic from services and controllers.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/{module}/mapper/{EntityName}Mapper.java
```

## Mapper Responsibilities

Mappers are responsible for:

* Entity creation
* Entity updates
* Entity to DTO conversion
* DTO to Entity conversion

Mappers are not responsible for:

* Business logic
* Validation
* Security
* Repository access
* Transactions

## Mapper Strategy

Preferred approach:

```text
Manual Mapping
```

Avoid introducing MapStruct unless explicitly requested.

Generated code should remain readable and debuggable.

## Mapper Rules

Generate a Spring component:

```java
@Component
```

Example:

```java
@Component
public class UserMapper {
}
```

## Required Methods

Generate:

```java
toEntity(...)
toResponse(...)
updateEntity(...)
```

## Create Mapping

Example:

```java
public User toEntity(
        CreateUserRequest request) {

    if (request == null) {
        return null;
    }

    return User.builder()
            .firstName(request.getFirstName())
            .lastName(request.getLastName())
            .email(request.getEmail())
            .build();
}
```

## Response Mapping

Example:

```java
public UserResponse toResponse(
        User entity) {

    if (entity == null) {
        return null;
    }

    return UserResponse.builder()
            .id(entity.getId())
            .firstName(entity.getFirstName())
            .lastName(entity.getLastName())
            .email(entity.getEmail())
            .build();
}
```

## Update Mapping

Update methods must modify the existing entity.

Example:

```java
public void updateEntity(
        User entity,
        UpdateUserRequest request) {

    if (entity == null || request == null) {
        return;
    }

    entity.setFirstName(
        request.getFirstName()
    );

    entity.setLastName(
        request.getLastName()
    );
}
```

## Null Safety Rules

Every mapper method must handle:

```java
null
```

inputs safely.

## Entity Rules

Mappers may access entities.

Controllers may not.

Services may call mappers.

Repositories must never call mappers.

## DTO Rules

Mappers convert:

```text
Create DTO -> Entity
Update DTO -> Entity
Entity -> Response DTO
```

## Audit Rules

Do not map:

```java
createdAt
updatedAt
deletedAt
createdBy
updatedBy
deletedBy
```

unless explicitly requested.

These fields belong to infrastructure concerns.

## Security Rules

Do not map:

```java
passwordHash
secretKey
jwtToken
```

unless explicitly requested.

Sensitive information should not be exposed accidentally.

## Enum Rules

Map enums directly.

Example:

```java
response.setStatus(
    entity.getStatus()
);
```

## Collection Rules

Generate collection mapping helpers.

Example:

```java
public List<UserResponse> toResponseList(
        List<User> entities) {

    if (entities == null) {
        return Collections.emptyList();
    }

    return entities.stream()
            .map(this::toResponse)
            .toList();
}
```

## Nested DTO Rules

Map nested DTOs only when requested.

Avoid deep object graphs by default.

Prefer summary DTOs.

## Builder Rules

When entities support builders:

```java
Entity.builder()
```

should be preferred.

## Example Input

```text
Create mapper for User entity.
```

## Example Output

```java
@Component
public class UserMapper {

    public User toEntity(
            CreateUserRequest request) {
    }

    public UserResponse toResponse(
            User entity) {
    }

    public void updateEntity(
            User entity,
            UpdateUserRequest request) {
    }

    public List<UserResponse> toResponseList(
            List<User> entities) {
    }
}
```

## Quality Checklist

Before finishing verify:

* @Component exists
* No business logic exists
* No repository access exists
* No validation exists
* No security logic exists
* Null handling exists
* Audit fields are not mapped
* Sensitive fields are not exposed
* Collection helpers exist
* DTO conversion is complete
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

