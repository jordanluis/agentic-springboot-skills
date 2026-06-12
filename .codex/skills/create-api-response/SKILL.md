---
name: create-api-response
description: Generate consistent API response wrappers such as ApiResponse, PageResponse, ErrorResponse, and response factories for DTO-driven Spring Boot APIs following the jordanluis Enterprise Architecture.
---

# Skill: Create API Response

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready API response wrappers following the jordanluis Enterprise Architecture.

API responses provide consistent contracts for REST clients, error handling, pagination, correlation IDs, and future microservice extraction.

Response wrappers must remain DTO-driven.

They must never expose JPA entities.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-controller/skill.md
* skills/create-pagination/skill.md
* skills/create-exception/skill.md
* skills/create-global-exception-handler/skill.md
* skills/create-search-endpoint/skill.md

## Output Location

API response:

```text
src/main/java/{basePackage}/common/dto/response/ApiResponse.java
```

Page response:

```text
src/main/java/{basePackage}/common/dto/response/PageResponse.java
```

Error response:

```text
src/main/java/{basePackage}/common/dto/response/ErrorResponse.java
```

Optional response factory:

```text
src/main/java/{basePackage}/common/dto/response/ResponseFactory.java
```

## Response Philosophy

APIs should be predictable.

Clients should receive consistent response shapes.

Controllers may return direct DTOs for simple APIs when existing project conventions allow it.

Enterprise APIs should prefer:

```text
ApiResponse<T>
PageResponse<T>
ErrorResponse
```

## ApiResponse Rules

Generate:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ApiResponse<T> {

    private boolean success;

    private String code;

    private String message;

    private T data;

    private String correlationId;

    private LocalDateTime timestamp;
}
```

## PageResponse Rules

Generate or reuse:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PageResponse<T> {

    private List<T> content;

    private int page;

    private int size;

    private long totalElements;

    private int totalPages;

    private boolean first;

    private boolean last;
}
```

If the project already has a page wrapper, reuse it.

Do not create duplicate pagination wrappers.

## ErrorResponse Rules

Generate:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ErrorResponse {

    private String code;

    private String message;

    private String path;

    private String correlationId;

    private LocalDateTime timestamp;
}
```

Optional validation details:

```java
private List<FieldErrorResponse> fieldErrors;
```

## Field Error Rules

When validation details are needed, generate:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FieldErrorResponse {

    private String field;

    private String message;
}
```

Do not expose raw framework exception internals.

## Controller Rules

Controllers may return:

```java
ApiResponse<UserResponse>
```

Example:

```java
@PostMapping
@PreAuthorize("hasAuthority('users.write')")
public ApiResponse<UserResponse> create(
        @Valid
        @RequestBody
        CreateUserRequest request) {

    UserResponse response =
        userService.create(request);

    return ApiResponse.<UserResponse>builder()
            .success(true)
            .code("USER_CREATED")
            .message("User created")
            .data(response)
            .timestamp(LocalDateTime.now())
            .build();
}
```

If direct DTO responses are the existing convention, do not force wrappers into unrelated endpoints.

## Service Rules

Services should return domain API DTOs, not HTTP wrappers.

Good:

```java
UserResponse create(CreateUserRequest request);
```

Avoid:

```java
ApiResponse<UserResponse> create(CreateUserRequest request);
```

Response wrapping belongs at API boundary or response factory layer.

## DTO Rules

Response wrappers must contain DTOs only.

Good:

```java
ApiResponse<UserResponse>
```

Bad:

```java
ApiResponse<User>
```

Entities must never be exposed.

## Correlation ID Rules

Responses should include:

```text
correlationId
```

when correlation ID infrastructure exists.

Recommended header:

```text
X-Correlation-ID
```

If a correlation ID provider exists, use it.

Do not generate duplicate correlation infrastructure when the project already has one.

## Timestamp Rules

Use:

```java
LocalDateTime
```

for response timestamps unless project standards require `Instant`.

Keep timestamp generation centralized when a response factory exists.

## Response Factory Rules

Generate a response factory when controllers would otherwise duplicate response building.

Example:

```java
@Component
@RequiredArgsConstructor
public class ResponseFactory {

    public <T> ApiResponse<T> success(
            String code,
            String message,
            T data) {

        return ApiResponse.<T>builder()
                .success(true)
                .code(code)
                .message(message)
                .data(data)
                .timestamp(LocalDateTime.now())
                .build();
    }
}
```

Avoid overusing factories for simple projects.

Follow existing conventions.

## Error Handling Rules

`GlobalExceptionHandler` should return:

```java
ErrorResponse
```

or:

```java
ResponseEntity<ErrorResponse>
```

Do not return inconsistent error shapes from different handlers.

## Pagination Integration Rules

Paged endpoints should return:

```java
PageResponse<UserResponse>
```

or:

```java
ApiResponse<PageResponse<UserResponse>>
```

according to project conventions.

Do not return:

```java
Page<User>
```

## Security Rules

Response wrappers must not include:

* Passwords
* JWT tokens unless endpoint is authentication response
* Secrets
* Internal stack traces
* SecurityContext details
* Authorities unless explicitly required

## Multi-Tenant Rules

Do not expose tenant internals unnecessarily.

Tenant id may be returned only when:

* The endpoint is tenant administration
* The client contract requires it
* The resource naturally displays tenant ownership

## Example Input

```text
Create API response wrappers.
```

## Example Output

```text
ApiResponse.java
PageResponse.java
ErrorResponse.java
FieldErrorResponse.java
ResponseFactory.java
```

## AI Agent Rules

Agents must:

* Search for existing response wrappers before generating new ones
* Reuse project conventions
* Keep wrappers in common DTO response packages
* Return DTOs, never entities
* Keep HTTP wrappers out of service contracts by default
* Include correlation id when infrastructure exists
* Standardize error response shape
* Support pagination response shape
* Avoid exposing sensitive data
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated API responses must not:

* Wrap JPA entities
* Include stack traces in client responses
* Duplicate existing wrappers
* Force wrappers into services
* Leak JWT tokens outside auth responses
* Expose sensitive data
* Expose tenant internals unnecessarily
* Create inconsistent error shapes

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Existing wrappers were checked
* ApiResponse exists when needed
* PageResponse exists or is reused
* ErrorResponse exists or is reused
* DTOs are wrapped, not entities
* Services do not return HTTP wrappers unless convention requires it
* Correlation id is supported when available
* Error shape is consistent
* Pagination shape is consistent
* Sensitive data is excluded
* Tenant internals are not leaked
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

