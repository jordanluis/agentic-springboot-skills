---
name: create-controller
description: Generate production-ready REST controllers with DTO-driven APIs, ApplicationConfig paths, @PreAuthorize permissions, validation, and thin-controller boundaries following the jordanluis Enterprise Architecture.
---

# Skill: Create Controller

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready REST controllers following the jordanluis Enterprise Architecture.

Controllers expose APIs, enforce permissions, validate requests, and delegate business logic to services.

Controllers must remain thin.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/{module}/controller/{EntityName}Controller.java
```

## Controller Responsibilities

Controllers are responsible for:

* Exposing REST endpoints
* Request validation
* Permission enforcement
* Request/response mapping
* HTTP concerns

Controllers are not responsible for:

* Business logic
* Persistence logic
* Repository access
* JWT parsing
* Ownership validation
* Audit logic

## Controller Rules

Controllers must use:

```java
@RestController
@RequestMapping(...)
@RequiredArgsConstructor
```

Example:

```java
@RestController
@RequestMapping(ApplicationConfig.USERS_PATH)
@RequiredArgsConstructor
public class UserController {
}
```

## Path Rules

Controllers must use:

```java
ApplicationConfig
```

Never hardcode root paths.

Good:

```java
@RequestMapping(ApplicationConfig.USERS_PATH)
```

Bad:

```java
@RequestMapping("/api/v1/users")
```

## Security Rules

Controllers enforce permissions.

Use:

```java
@PreAuthorize(...)
```

Examples:

```java
@PreAuthorize("hasAuthority('users.read')")
```

```java
@PreAuthorize("hasAuthority('users.write')")
```

```java
@PreAuthorize("hasAuthority('users.delete')")
```

## Permission Constants

When available, use module constants.

Example:

```java
@PreAuthorize(
    "hasAuthority(T(com.jordanluis.users.constant.UsersPermissions).USERS_WRITE)"
)
```

## Dependency Injection Rules

Use constructor injection.

Example:

```java
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;
}
```

Never use:

```java
@Autowired
```

## DTO Rules

Controllers use DTOs only.

Good:

```java
CreateUserRequest
UpdateUserRequest
UserResponse
```

Bad:

```java
User
Role
Invoice
```

Entities must never be exposed through APIs.

## Validation Rules

Validate requests using:

```java
@Valid
```

Example:

```java
@PostMapping
public UserResponse create(
        @Valid
        @RequestBody
        CreateUserRequest request) {

    return userService.create(request);
}
```

## CRUD Endpoints

Recommended endpoints:

Create:

```java
@PostMapping
```

Read by id:

```java
@GetMapping("/{id}")
```

Update:

```java
@PutMapping("/{id}")
```

Delete:

```java
@DeleteMapping("/{id}")
```

List:

```java
@GetMapping
```

## Create Endpoint Example

```java
@PostMapping
@PreAuthorize("hasAuthority('users.write')")
public UserResponse create(
        @Valid
        @RequestBody
        CreateUserRequest request) {

    return userService.create(request);
}
```

## Find By Id Example

```java
@GetMapping("/{id}")
@PreAuthorize("hasAuthority('users.read')")
public UserResponse findById(
        @PathVariable
        UUID id) {

    return userService.findById(id);
}
```

## Update Example

```java
@PutMapping("/{id}")
@PreAuthorize("hasAuthority('users.write')")
public UserResponse update(
        @PathVariable
        UUID id,

        @Valid
        @RequestBody
        UpdateUserRequest request) {

    return userService.update(id, request);
}
```

## Delete Example

```java
@DeleteMapping("/{id}")
@PreAuthorize("hasAuthority('users.delete')")
public void delete(
        @PathVariable
        UUID id) {

    userService.delete(id);
}
```

## Pagination Rules

Paged endpoints should support:

```java
Pageable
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

## Response Rules

Controllers should return:

```java
Response DTOs
```

or

```java
ApiResponse<T>
```

according to project conventions.

Controllers must never return entities.

## Exception Rules

Controllers must not contain:

```java
try/catch
```

for business exceptions.

Exception handling must be centralized.

Example:

```text
GlobalExceptionHandler
```

## Ownership Rules

Controllers must not validate ownership.

Bad:

```java
if (!invoice.belongsTo(...))
```

Ownership validation belongs to services.

## Multi-Tenant Rules

Controllers must not parse tenant information.

Controllers should delegate to services.

Tenant resolution belongs to infrastructure.

## Security Context Rules

Controllers must not parse JWT tokens.

Controllers must not use:

```java
SecurityContextHolder
```

directly.

Use abstractions if user information is needed.

## Logging Rules

Controllers should not contain repetitive logging.

Logging should be centralized through:

```text
AOP
Filters
Interceptors
```

## OpenAPI Rules

If OpenAPI is enabled, generate:

```java
@Tag
@Operation
```

annotations.

Example:

```java
@Tag(name = "Users")
@RestController
public class UserController {
}
```

## Example Input

```text
Create controller for User entity.
```

## Example Output

```java
@RestController
@RequestMapping(ApplicationConfig.USERS_PATH)
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @PostMapping
    @PreAuthorize("hasAuthority('users.write')")
    public UserResponse create(
            @Valid
            @RequestBody
            CreateUserRequest request) {

        return userService.create(request);
    }
}
```

## Quality Checklist

Before finishing verify:

* @RestController exists
* @RequestMapping uses ApplicationConfig
* @RequiredArgsConstructor exists
* DTOs are used
* @Valid is used
* @PreAuthorize exists
* No entities are exposed
* No repositories are injected
* No business logic exists
* No ownership validation exists
* No JWT parsing exists
* No SecurityContext access exists
* No repetitive logging exists
* OpenAPI annotations exist when requested
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

