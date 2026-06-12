---
name: create-openapi
description: Generate OpenAPI documentation with springdoc, @Tag, @Operation, @Schema, JWT security scheme, permission notes, error responses, pagination, and DTO-only schemas.
---

# Skill: Create OpenAPI Documentation

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready OpenAPI documentation following the jordanluis Enterprise Architecture.

APIs must be self-documenting and easily consumable by:

* Frontend teams
* Mobile teams
* Integration teams
* AI Coding Agents
* Future Microservices

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/{module}/controller
```

and

```text
src/main/java/{basePackage}/common/config
```

## Required Dependencies

Preferred library:

```text
springdoc-openapi
```

Spring Boot 3 compatible.

## Required Components

Generate:

```text
OpenApiConfig
Swagger Security Configuration
Controller Documentation
DTO Documentation
```

## OpenAPI Philosophy

Documentation should be generated from code.

Avoid manually maintained API documentation.

Documentation must remain synchronized with implementation.

## OpenApiConfig

Generate:

```java
@Configuration
public class OpenApiConfig {
}
```

Use:

```java
@Bean
public OpenAPI customOpenAPI()
```

## API Information

Generate:

```java
new Info()
    .title(...)
    .version(...)
    .description(...)
```

Example:

```text
jordanluis Enterprise API
```

## Controller Documentation

Generate:

```java
@Tag
```

Example:

```java
@Tag(
    name = "Users",
    description = "User management operations"
)
```

## Operation Documentation

Generate:

```java
@Operation
```

Example:

```java
@Operation(
    summary = "Create user",
    description = "Creates a new user"
)
```

## Response Documentation

Generate:

```java
@ApiResponse
```

Examples:

```java
@ApiResponse(
    responseCode = "200",
    description = "Success"
)
```

```java
@ApiResponse(
    responseCode = "404",
    description = "Resource not found"
)
```

```java
@ApiResponse(
    responseCode = "403",
    description = "Access denied"
)
```

## Request Body Documentation

Generate:

```java
@RequestBody
```

documentation when applicable.

Example:

```java
@io.swagger.v3.oas.annotations.parameters.RequestBody(
    description = "User creation request"
)
```

## DTO Documentation

Generate:

```java
@Schema
```

Example:

```java
@Schema(
    description = "User email"
)
private String email;
```

## Entity Rules

Do not document entities.

Document DTOs only.

APIs must expose contracts, not persistence models.

## Security Documentation

Document permissions.

Example:

```java
@Operation(
    summary = "Delete user"
)
```

Description:

```text
Requires permission users.delete
```

## JWT Security Scheme

Generate:

```java
SecurityScheme
```

Example:

```java
@SecurityScheme(
    name = "Bearer Authentication",
    type = SecuritySchemeType.HTTP,
    scheme = "bearer",
    bearerFormat = "JWT"
)
```

## Protected Endpoints

Generate:

```java
@SecurityRequirement(
    name = "Bearer Authentication"
)
```

on protected controllers.

## Public Endpoints

Do not require:

```text
/auth/login
/auth/refresh
/health
```

authentication.

## Error Documentation

Document:

```text
400
401
403
404
500
```

responses when applicable.

## Pagination Documentation

Document:

```java
Pageable
```

parameters.

Example:

```text
page
size
sort
```

## Multi-Tenant Documentation

Document tenant behavior.

Example:

```text
Data is isolated per tenant.
Cross-tenant access is forbidden.
```

## CRUD Documentation

Create:

```java
@Operation(
    summary = "Create"
)
```

Read:

```java
@Operation(
    summary = "Find by id"
)
```

Update:

```java
@Operation(
    summary = "Update"
)
```

Delete:

```java
@Operation(
    summary = "Delete"
)
```

## Example Input

```text
Generate OpenAPI documentation for UserController.
```

## Example Output

```text
OpenApiConfig

@Tag
@Operation
@ApiResponse
@SecurityRequirement
@Schema
```

generated throughout the API layer.

## AI Agent Rules

Agents must:

* Document all public endpoints
* Document request DTOs
* Document response DTOs
* Document security requirements
* Avoid documenting entities
* Keep OpenAPI synchronized with code

## Quality Checklist

Before finishing verify:

* OpenApiConfig exists
* OpenAPI bean exists
* Controllers use @Tag
* Endpoints use @Operation
* Responses use @ApiResponse
* DTOs use @Schema
* JWT security scheme exists
* Protected endpoints are documented
* Error responses are documented
* Entities are not documented
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

