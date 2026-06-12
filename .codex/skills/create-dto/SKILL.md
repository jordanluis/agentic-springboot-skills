---
name: create-dto
description: Generate request, response, detail, summary, and search DTOs with validation annotations and no JPA/entity leakage following the jordanluis Enterprise Architecture.
---

# Skill: Create DTO

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready DTOs following the jordanluis Enterprise Architecture.

DTOs isolate REST APIs from JPA entities and provide explicit contracts between clients and services.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## DTO Types

Generate DTOs for:

* Create Request
* Update Request
* Response
* Detail Response
* Summary Response
* Search Request

Generate only those requested by the user.

## Output Location

Requests:

```text
src/main/java/{basePackage}/{module}/dto/request
```

Responses:

```text
src/main/java/{basePackage}/{module}/dto/response
```

## Naming Rules

Examples:

```text
CreateUserRequest
UpdateUserRequest
UserResponse
UserDetailResponse
UserSummaryResponse
UserSearchRequest
```

## DTO Rules

DTOs must:

* Never extend BaseEntity
* Never contain JPA annotations
* Never contain repository logic
* Never contain service logic
* Never contain business rules
* Be immutable when possible
* Use validation annotations for requests
* Be serialization friendly

## Lombok Rules

Use:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
```

## Validation Rules

Create and Update requests must include validation.

Examples:

```java
@NotBlank
private String name;
```

```java
@NotNull
private UUID roleId;
```

```java
@Email
private String email;
```

```java
@Size(max = 120)
private String name;
```

## Request DTO Rules

Request DTOs represent client input.

Example:

```java
public class CreateUserRequest {

    @NotBlank
    @Size(max = 120)
    private String firstName;

    @NotBlank
    @Size(max = 120)
    private String lastName;

    @Email
    @NotBlank
    private String email;
}
```

## Response DTO Rules

Response DTOs represent API output.

Response DTOs may contain:

```java
UUID id;
String name;
String email;
```

Audit fields only when explicitly requested.

## Detail Response Rules

Detail responses may include:

* nested DTOs
* audit fields
* metadata

Example:

```java
UserDetailResponse
 ├─ UserResponse
 ├─ Roles
 ├─ Permissions
 └─ Audit Data
```

## Summary Response Rules

Summary responses should remain lightweight.

Example:

```java
UUID id;
String name;
String status;
```

## Enum Rules

Expose enums directly when appropriate.

Example:

```java
private UserStatus status;
```

## Entity Rules

DTOs must never expose entities.

Bad:

```java
private User user;
```

Good:

```java
private UserResponse user;
```

## Pagination Rules

Paged endpoints should use:

```java
PageResponse<T>
```

or application standard wrappers.

## Multi-Tenant Rules

Tenant identifiers should only be exposed when required.

Avoid leaking tenant internals unnecessarily.

## Example Input

```text
Create DTOs for User.

Fields:

firstName
lastName
email
status
```

## Example Output

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CreateUserRequest {

    @NotBlank
    @Size(max = 120)
    private String firstName;

    @NotBlank
    @Size(max = 120)
    private String lastName;

    @Email
    @NotBlank
    private String email;
}
```

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserResponse {

    private UUID id;
    private String firstName;
    private String lastName;
    private String email;
    private UserStatus status;
}
```

## Quality Checklist

Before finishing verify:

* No JPA annotations exist
* No entities are exposed
* Validation annotations exist
* Naming conventions are respected
* Package location is correct
* DTO purpose is clear
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

