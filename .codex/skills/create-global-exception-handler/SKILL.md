---
name: create-global-exception-handler
description: Generate a production-ready @RestControllerAdvice GlobalExceptionHandler with consistent ErrorResponse mapping for validation, business, security, tenant, not-found, and unexpected errors.
---

# Skill: Create Global Exception Handler

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a production-ready global exception handler following the jordanluis Enterprise Architecture.

Global exception handling centralizes HTTP error translation so controllers remain thin and services throw explicit business exceptions.

The handler must provide consistent REST error responses, safe logging, validation error mapping, security error mapping, tenant error mapping, and correlation ID support.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-exception/skill.md
* skills/create-api-response/skill.md
* skills/create-controller/skill.md
* skills/create-service/skill.md
* skills/create-tenant-context/skill.md

## Output Location

Global exception handler:

```text
src/main/java/{basePackage}/common/exception/GlobalExceptionHandler.java
```

Error response:

```text
src/main/java/{basePackage}/common/dto/response/ErrorResponse.java
```

Field error response:

```text
src/main/java/{basePackage}/common/dto/response/FieldErrorResponse.java
```

Custom exceptions:

```text
src/main/java/{basePackage}/common/exception
```

## Exception Handling Philosophy

Controllers must not contain repetitive `try/catch`.

Services throw explicit exceptions.

The global handler translates exceptions into HTTP responses.

Unexpected exceptions are logged.

Sensitive details are not returned to clients.

## Required Components

Generate or reuse:

```text
GlobalExceptionHandler
ErrorResponse
FieldErrorResponse
BusinessException
ResourceNotFoundException
ValidationException
UnauthorizedException
AccessDeniedException
TenantAccessDeniedException
```

Do not duplicate classes when they already exist.

## Handler Rules

Generate:

```java
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {
}
```

Use:

```java
@ExceptionHandler
```

Return:

```java
ResponseEntity<ErrorResponse>
```

or project standard response type.

## ErrorResponse Rules

Recommended response:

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

    private List<FieldErrorResponse> fieldErrors;
}
```

Do not expose:

* stack traces
* exception class names
* SQL statements
* tokens
* secrets

## Business Exception Mapping

Maps to:

```text
HTTP 400
```

Example:

```java
@ExceptionHandler(BusinessException.class)
public ResponseEntity<ErrorResponse> handleBusiness(
        BusinessException ex,
        HttpServletRequest request) {

    return ResponseEntity
            .badRequest()
            .body(error(
                "BUSINESS_ERROR",
                ex.getMessage(),
                request
            ));
}
```

## Resource Not Found Mapping

Maps to:

```text
HTTP 404
```

Example:

```java
@ExceptionHandler(ResourceNotFoundException.class)
public ResponseEntity<ErrorResponse> handleNotFound(
        ResourceNotFoundException ex,
        HttpServletRequest request) {

    return ResponseEntity
            .status(HttpStatus.NOT_FOUND)
            .body(error(
                "NOT_FOUND",
                ex.getMessage(),
                request
            ));
}
```

## Validation Exception Mapping

Handle:

```java
MethodArgumentNotValidException
```

Example:

```java
@ExceptionHandler(MethodArgumentNotValidException.class)
public ResponseEntity<ErrorResponse> handleValidation(
        MethodArgumentNotValidException ex,
        HttpServletRequest request) {
}
```

Return field-level errors when useful.

Example:

```java
List<FieldErrorResponse> fieldErrors =
    ex.getBindingResult()
        .getFieldErrors()
        .stream()
        .map(fieldError ->
            FieldErrorResponse.builder()
                .field(fieldError.getField())
                .message(fieldError.getDefaultMessage())
                .build()
        )
        .toList();
```

## Constraint Violation Mapping

Handle:

```java
ConstraintViolationException
```

Use for parameter validation failures.

Maps to:

```text
HTTP 400
```

## Unauthorized Mapping

Maps to:

```text
HTTP 401
```

Example:

```java
@ExceptionHandler(UnauthorizedException.class)
public ResponseEntity<ErrorResponse> handleUnauthorized(
        UnauthorizedException ex,
        HttpServletRequest request) {
}
```

## Access Denied Mapping

Maps to:

```text
HTTP 403
```

Handle:

```java
AccessDeniedException
```

and project-specific access denied exceptions.

Avoid returning permission internals to clients.

## Tenant Access Denied Mapping

Maps to:

```text
HTTP 403
```

Example code:

```text
TENANT_ACCESS_DENIED
```

Tenant access failures must not reveal whether another tenant's resource exists.

## Authentication Exception Mapping

Spring Security authentication failures may be handled by:

```text
AuthenticationEntryPoint
```

or global exception handling depending on project configuration.

Keep security failure responses consistent.

## Unexpected Exception Mapping

Catch unexpected exceptions.

Maps to:

```text
HTTP 500
```

Example:

```java
@ExceptionHandler(Exception.class)
public ResponseEntity<ErrorResponse> handleUnexpected(
        Exception ex,
        HttpServletRequest request) {

    log.error(
        "Unexpected error. path={}",
        request.getRequestURI(),
        ex
    );

    return ResponseEntity
            .status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body(error(
                "INTERNAL_ERROR",
                "Unexpected error",
                request
            ));
}
```

## Correlation ID Rules

Include:

```text
correlationId
```

when available.

Recommended header:

```text
X-Correlation-ID
```

Use existing correlation infrastructure when present.

Do not generate duplicate providers.

## Logging Rules

Log unexpected exceptions.

Log security and tenant violations carefully.

Do not log:

* Passwords
* JWT tokens
* Secrets
* API keys
* Sensitive personal data
* Full request bodies by default

Expected business exceptions usually do not need stack traces.

## Controller Rules

Controllers must not contain:

```java
try/catch
```

for business exceptions.

Controllers should rely on:

```text
GlobalExceptionHandler
```

## Service Rules

Services should throw explicit exceptions.

Example:

```java
throw new BusinessException(
    "Email already exists"
);
```

Avoid:

```java
throw new RuntimeException();
```

## Multi-Tenant Rules

Cross-tenant access should throw:

```java
TenantAccessDeniedException
```

The response must not reveal protected resource details.

## Response Shape Rules

All error handlers must return the same error response shape.

Avoid mixing:

```text
String
Map
ErrorResponse
ApiResponse
```

inside the same API.

## Testing Rules

Generate tests when requested or when changing existing behavior.

Verify:

* Business exception maps to 400
* Resource not found maps to 404
* Validation errors map to 400
* Unauthorized maps to 401
* Access denied maps to 403
* Tenant access denied maps to 403
* Unexpected exceptions map to 500
* Error response shape is consistent
* Sensitive details are not returned

## Example Input

```text
Create global exception handler.
```

## Example Output

```text
GlobalExceptionHandler.java
ErrorResponse.java
FieldErrorResponse.java
Exception mappings for business, validation, security, tenant, and unexpected errors
```

## AI Agent Rules

Agents must:

* Search for existing exception classes first
* Reuse existing `ErrorResponse` if available
* Generate `@RestControllerAdvice`
* Map exceptions to correct HTTP statuses
* Keep error response shape consistent
* Include validation field errors when useful
* Include correlation id when available
* Avoid leaking sensitive data
* Avoid stack traces in client responses
* Keep controllers free of try/catch blocks
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated global exception handlers must not:

* Return raw exception objects
* Return stack traces to clients
* Log secrets
* Mix inconsistent error formats
* Hide all errors as HTTP 200
* Convert tenant access failures into 404 unless explicitly required by policy
* Duplicate existing handlers without reviewing them
* Put business logic in the handler

## Quality Checklist

Before finishing verify:

* Full target path is correct
* `GlobalExceptionHandler` exists
* `@RestControllerAdvice` exists
* ErrorResponse exists or is reused
* Validation errors are mapped
* Business errors map to 400
* Not found errors map to 404
* Unauthorized errors map to 401
* Access denied errors map to 403
* Tenant access denied maps to 403
* Unexpected errors map to 500
* Correlation id is included when available
* Sensitive data is not logged
* Stack traces are not returned to clients
* Controllers do not contain repetitive try/catch
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

