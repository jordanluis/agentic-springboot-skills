---
name: create-openapi-contract-review
description: Review OpenAPI contracts for DTO boundaries, documented permissions, tenant behavior, error response consistency, pagination, search filters, versioning, and sensitive-data exposure.
---

# Skill: Create OpenAPI Contract Review

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Review OpenAPI contracts for compliance with the jordanluis Enterprise Architecture.

This skill helps AI agents verify that REST APIs are DTO-driven, permission-documented, tenant-aware, error-consistent, pagination-aware, and safe for frontend, mobile, integration teams, and future microservices.

## Architecture References

Before reviewing OpenAPI contracts, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-openapi/skill.md
* skills/create-controller/skill.md
* skills/create-api-response/skill.md
* skills/create-global-exception-handler/skill.md
* skills/review-architecture/skill.md

## Output Location

Review output may be returned as:

```text
Chat response
Pull request review
docs/reviews/openapi-contract-review.md
```

Only create a review document when requested.

## Review Philosophy

OpenAPI is an API contract.

It must represent the actual behavior of the system.

Review for:

* DTO boundaries
* Security documentation
* Error response consistency
* Pagination contract
* Tenant isolation notes
* Version stability
* Client usability
* Microservice readiness

## Contract Sources

Review any available source:

```text
Controller annotations
DTO annotations
OpenApiConfig
Generated openapi.json
Generated openapi.yaml
Swagger UI output
API documentation files
```

Prefer generated OpenAPI output when available.

## Finding Format

Findings must lead the response.

Order by severity:

```text
Critical
High
Medium
Low
```

Each finding should include:

* Severity
* Contract path or file path
* Problem
* Impact
* Recommendation

## DTO Boundary Rules

Verify:

* Request schemas are DTOs
* Response schemas are DTOs
* Entities are not exposed
* Internal audit fields are not exposed unless requested
* Sensitive fields are not documented

Flag schemas named like entities when they expose persistence internals.

## Endpoint Rules

Verify:

* Paths use versioned API base path
* Resource names are stable
* CRUD methods use expected HTTP verbs
* Search endpoints are explicit
* Path variables use UUID format
* Request bodies exist only where appropriate

Examples:

```text
POST /api/v1/users
GET /api/v1/users/{id}
PUT /api/v1/users/{id}
DELETE /api/v1/users/{id}
GET /api/v1/users/search
```

## Security Documentation Rules

Verify protected endpoints document:

```text
Bearer JWT
Required permission
401 response
403 response
```

Permissions must use:

```text
{module}.{action}
```

Flag role-based documentation.

## Public Endpoint Rules

Public endpoints must be explicit.

Examples:

```text
/auth/login
/auth/refresh
/health
/actuator/health
```

Do not allow ambiguous public access in documentation.

## Multi-Tenant Documentation Rules

Tenant-owned endpoints should document:

```text
Data is isolated per tenant.
Cross-tenant access is forbidden.
```

Tenant id must not appear as an ordinary request field unless the endpoint is platform administration.

Flag tenant id in ordinary create/update request contracts.

## Pagination Contract Rules

Paged endpoints must document:

```text
page
size
sort
```

Response must include page metadata.

Examples:

```text
content
page
size
totalElements
totalPages
first
last
```

Flag list endpoints without pagination for large resources.

## Search Contract Rules

Search endpoints must document:

* Filter fields
* Enum values
* Date ranges
* Validation limits
* Pagination
* Sorting

Search response must not return entities.

## Error Contract Rules

Verify all endpoints document relevant errors:

```text
400 Validation error
401 Unauthorized
403 Forbidden
404 Not found
409 Conflict when applicable
500 Internal error
```

Error schema should be consistent.

Recommended:

```text
ErrorResponse
```

## Validation Documentation Rules

DTO schemas should document:

* Required fields
* Max lengths
* Email format
* UUID format
* Enum values
* Numeric bounds
* Collection limits

## Enum Rules

Enums must be documented as controlled values.

Do not document raw string states when Java uses enums.

## Versioning Rules

OpenAPI info should include:

```text
title
version
description
security scheme
```

Breaking changes must be visible.

Avoid silent contract changes.

## Sensitive Data Rules

OpenAPI must not expose:

* passwordHash
* token internals
* secrets
* internal security principal fields
* stack traces
* deletedBy unless explicitly required

Authentication responses may expose access tokens intentionally.

## Example Input

```text
Review OpenAPI contract for users module.
```

## Example Output

```text
High - GET /api/v1/users

The endpoint returns an array without pagination metadata.

Impact:
Clients can request unbounded datasets and the contract does not scale.

Recommendation:
Return PageResponse<UserResponse> and document page, size, and sort parameters.
```

## AI Agent Rules

Agents must:

* Review generated contract, not only code annotations, when available
* Report findings first
* Order findings by severity
* Verify DTO-driven schemas
* Verify permissions are documented
* Verify tenant behavior is documented
* Verify error schemas are consistent
* Verify pagination contracts
* Flag entity exposure
* Flag role-based authorization documentation
* Use Spring Boot 3+ and Java 21 expectations

## Restrictions

OpenAPI contract reviews must not:

* Approve entity schemas as API contracts
* Ignore missing 401 or 403 responses
* Ignore tenant leakage
* Ignore missing pagination
* Recommend role-based authorization
* Accept inconsistent error formats
* Focus only on wording

## Quality Checklist

Before finishing verify:

* OpenAPI source was inspected
* Findings are ordered by severity
* Paths or files are referenced
* DTO schemas are verified
* Security scheme is verified
* Permissions are documented
* Public endpoints are explicit
* Tenant behavior is documented
* Error schema is consistent
* Pagination is documented
* Search filters are documented
* Sensitive data is excluded
* Recommendations follow existing skills

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

