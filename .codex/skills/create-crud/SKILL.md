---
name: create-crud
description: Generate complete CRUD implementations including entity, DTOs, repository, mapper, service, controller, validation, permissions, soft delete, and tenant awareness following the jordanluis Enterprise Architecture.
---

# Skill: Create CRUD

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a complete CRUD implementation following the jordanluis Enterprise Architecture.

This skill combines:

* Entity
* DTOs
* Repository
* Mapper
* Service
* Controller
* Permissions
* Validation
* Soft Delete

into a production-ready module.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Required skills:

* skills/create-entity/skill.md
* skills/create-dto/skill.md
* skills/create-repository/skill.md
* skills/create-service/skill.md
* skills/create-controller/skill.md
* skills/create-mapper/skill.md

## Purpose of CRUD

CRUD means:

```text
Create
Read
Update
Delete
```

The generated implementation must be:

* DTO-driven
* Permission-based
* Multi-tenant aware
* Soft-delete aware
* Microservice-ready

## Required Input

The agent must ask for or infer:

* Module
* Entity
* Fields
* Validation rules
* Permissions
* Tenant ownership
* Search fields
* Unique fields

## Generated Components

Generate:

```text
Entity
CreateRequest
UpdateRequest
Response

Repository

Mapper

Service
ServiceImpl

Controller
```

## Generated Structure

Example:

```text
users

├── controller
│   └── UserController
│
├── dto
│   ├── request
│   │   ├── CreateUserRequest
│   │   └── UpdateUserRequest
│   │
│   └── response
│       └── UserResponse
│
├── entity
│   └── User
│
├── mapper
│   └── UserMapper
│
├── repository
│   └── UserRepository
│
├── service
│   ├── UserService
│   └── impl
│       └── UserServiceImpl
```

## CRUD Operations

Generate:

```java
create(...)
findById(...)
update(...)
delete(...)
```

Optional:

```java
findAll(...)
search(...)
```

## Create Rules

Create must:

* Validate uniqueness
* Map request to entity
* Persist entity
* Return response DTO

Example:

```java
User entity =
    userMapper.toEntity(request);

entity =
    userRepository.save(entity);

return userMapper.toResponse(entity);
```

## Read Rules

Read must:

* Ignore deleted records
* Respect tenant ownership
* Return DTO

Example:

```java
findByIdAndDeletedAtIsNull(...)
```

## Update Rules

Update must:

* Load entity
* Validate ownership
* Apply mapper update
* Save entity
* Return DTO

## Delete Rules

Delete must:

* Use soft delete
* Populate deletedAt
* Populate deletedBy
* Never physically delete

Bad:

```java
repository.delete(entity);
```

Good:

```java
entity.setDeletedAt(
    LocalDateTime.now()
);
```

## Controller Rules

Generate:

```java
POST
GET
PUT
DELETE
```

Example:

```java
@PostMapping
```

```java
@GetMapping("/{id}")
```

```java
@PutMapping("/{id}")
```

```java
@DeleteMapping("/{id}")
```

## Permission Rules

Generate:

```text
entity.read
entity.write
entity.delete
```

Example:

```text
users.read
users.write
users.delete
```

Controller security:

```java
@PreAuthorize(
    "hasAuthority('users.read')"
)
```

## DTO Rules

Generate:

```text
CreateRequest
UpdateRequest
Response
```

Never expose entities.

## Repository Rules

Generate:

```java
findByIdAndDeletedAtIsNull(...)
```

```java
existsBy...AndDeletedAtIsNull(...)
```

Tenant-aware when required.

## Mapper Rules

Generate:

```java
toEntity(...)
toResponse(...)
updateEntity(...)
```

## Validation Rules

Use:

```java
@NotBlank
@NotNull
@Size
@Email
@Positive
```

as appropriate.

## Ownership Rules

Services must validate:

```java
tenantId
```

when applicable.

Controllers must not.

## Auditing Rules

Generated CRUD must be compatible with:

```text
AOP Auditing
```

and:

```java
BaseEntity
```

## Exception Rules

Generate usage of:

```java
ResourceNotFoundException
```

```java
BusinessException
```

```java
TenantAccessDeniedException
```

## Pagination Rules

Optional:

```java
PageResponse<T>
```

```java
Pageable
```

Support should be generated when requested.

## Search Rules

Optional search endpoint:

```java
GET /search
```

using:

```text
name
code
status
```

or user-provided fields.

## Multi-Tenant Rules

If tenant-aware:

Repository:

```java
findByIdAndTenantIdAndDeletedAtIsNull(...)
```

Service:

```java
ownership validation
```

Controller:

```java
no tenant logic
```

## Example Input

```text
Create CRUD for User.

Fields:

firstName
lastName
email
status
```

## Example Output

```text
User

CreateUserRequest
UpdateUserRequest
UserResponse

UserRepository

UserMapper

UserService
UserServiceImpl

UserController
```

## Restrictions

Generated CRUD must not:

* Expose entities
* Use repository from controller
* Parse JWT
* Use SecurityContext directly
* Physically delete records
* Use role-based authorization

## Quality Checklist

Before finishing verify:

* Entity exists
* DTOs exist
* Repository exists
* Mapper exists
* Service exists
* ServiceImpl exists
* Controller exists
* Soft delete exists
* Permissions exist
* DTOs are used
* Validation exists
* Ownership validation exists
* Multi-tenancy is respected
* Controllers remain thin
* Services contain business logic
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

