---
name: create-exception
description: Generate centralized exception handling classes, ErrorResponse, GlobalExceptionHandler, and REST-friendly business, validation, security, and tenant exception mappings.
---

# Skill: Create Exception Handling

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready exception handling following the jordanluis Enterprise Architecture.

Exception handling must be:

* Centralized
* Predictable
* Consistent
* REST-friendly
* Easy to maintain

Controllers must not contain repetitive try/catch blocks.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/common/exception
```

## Required Components

Generate:

```text
BusinessException
ResourceNotFoundException
ValidationException
UnauthorizedException
AccessDeniedException
TenantAccessDeniedException
GlobalExceptionHandler
ErrorResponse
```

## Exception Philosophy

Business logic should throw explicit exceptions.

Example:

```java
throw new ResourceNotFoundException(
    "User not found"
);
```

Avoid:

```java
throw new RuntimeException(
    "User not found"
);
```

## BusinessException

Purpose:

```text
Business rule violations
```

Example:

```java
public class BusinessException
        extends RuntimeException {

    public BusinessException(
            String message) {

        super(message);
    }
}
```

## ResourceNotFoundException

Purpose:

```text
Entity not found
```

Example:

```java
throw new ResourceNotFoundException(
    "Invoice not found"
);
```

## ValidationException

Purpose:

```text
Business validation failures
```

Examples:

```text
Invalid state transition
Invalid tenant ownership
Duplicate email
```

## UnauthorizedException

Purpose:

```text
User is not authenticated
```

Maps to:

```text
HTTP 401
```

## AccessDeniedException

Purpose:

```text
User lacks permission
```

Maps to:

```text
HTTP 403
```

## TenantAccessDeniedException

Purpose:

```text
Cross-tenant access attempt
```

Maps to:

```text
HTTP 403
```

## Error Response

Generate:

```java
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ErrorResponse {

    private String code;
    private String message;
    private String correlationId;
    private LocalDateTime timestamp;
}
```

## Global Exception Handler

Generate:

```java
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {
}
```

## Business Exception Mapping

```java
@ExceptionHandler(
    BusinessException.class
)
@ResponseStatus(
    HttpStatus.BAD_REQUEST
)
public ErrorResponse handleBusiness(
        BusinessException ex) {

    return ErrorResponse.builder()
            .code("BUSINESS_ERROR")
            .message(ex.getMessage())
            .timestamp(LocalDateTime.now())
            .build();
}
```

## Not Found Mapping

```java
@ExceptionHandler(
    ResourceNotFoundException.class
)
@ResponseStatus(
    HttpStatus.NOT_FOUND
)
public ErrorResponse handleNotFound(
        ResourceNotFoundException ex) {

    return ErrorResponse.builder()
            .code("NOT_FOUND")
            .message(ex.getMessage())
            .timestamp(LocalDateTime.now())
            .build();
}
```

## Validation Mapping

Handle:

```java
MethodArgumentNotValidException
```

Example:

```java
@ExceptionHandler(
    MethodArgumentNotValidException.class
)
@ResponseStatus(
    HttpStatus.BAD_REQUEST
)
public ErrorResponse handleValidation(
        MethodArgumentNotValidException ex) {

    String message =
        ex.getBindingResult()
                .getFieldErrors()
                .stream()
                .findFirst()
                .map(FieldError::getDefaultMessage)
                .orElse("Validation failed");

    return ErrorResponse.builder()
            .code("VALIDATION_ERROR")
            .message(message)
            .timestamp(LocalDateTime.now())
            .build();
}
```

## Unauthorized Mapping

Maps to:

```text
401
```

Example:

```java
@ExceptionHandler(
    UnauthorizedException.class
)
@ResponseStatus(
    HttpStatus.UNAUTHORIZED
)
```

## Access Denied Mapping

Maps to:

```text
403
```

Example:

```java
@ExceptionHandler(
    AccessDeniedException.class
)
@ResponseStatus(
    HttpStatus.FORBIDDEN
)
```

## Unexpected Exception Mapping

Catch-all handler:

```java
@ExceptionHandler(
    Exception.class
)
@ResponseStatus(
    HttpStatus.INTERNAL_SERVER_ERROR
)
public ErrorResponse handleUnexpected(
        Exception ex) {

    log.error(
        "Unexpected error",
        ex
    );

    return ErrorResponse.builder()
            .code("INTERNAL_ERROR")
            .message(
                "Unexpected error"
            )
            .timestamp(
                LocalDateTime.now()
            )
            .build();
}
```

## Correlation ID Rules

If correlation IDs exist:

```text
X-Correlation-ID
```

include them in:

```java
ErrorResponse
```

when available.

## Logging Rules

Log:

* Unexpected exceptions
* Infrastructure failures
* Integration failures

Do not log:

* Passwords
* JWT tokens
* Secrets
* Sensitive personal data

## Controller Rules

Controllers must not contain:

```java
try {
}
catch (...) {
}
```

for business exceptions.

GlobalExceptionHandler owns exception translation.

## Service Rules

Services should throw explicit exceptions.

Example:

```java
throw new BusinessException(
    "Email already exists"
);
```

## Multi-Tenant Rules

Cross-tenant access should throw:

```java
TenantAccessDeniedException
```

## Security Rules

Security failures should map consistently.

Examples:

```text
401 Unauthorized
403 Forbidden
```

## Example Input

```text
Create centralized exception handling.
```

## Example Output

```text
common/exception

BusinessException
ResourceNotFoundException
ValidationException
UnauthorizedException
AccessDeniedException
TenantAccessDeniedException
ErrorResponse
GlobalExceptionHandler
```

## Quality Checklist

Before finishing verify:

* GlobalExceptionHandler exists
* ErrorResponse exists
* BusinessException exists
* ResourceNotFoundException exists
* ValidationException exists
* UnauthorizedException exists
* AccessDeniedException exists
* TenantAccessDeniedException exists
* Validation errors are handled
* Unexpected exceptions are handled
* Sensitive data is not logged
* HTTP status codes are correct
* Controllers remain free of try/catch blocks
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

