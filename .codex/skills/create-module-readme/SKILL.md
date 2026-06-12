---
name: create-module-readme
description: Generate module README documentation describing purpose, responsibilities, endpoints, permissions, package structure, tenant behavior, and microservice readiness.
---

# Skill: Create Module README

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a professional README.md for a business module following the jordanluis Enterprise Architecture.

The generated documentation must be useful for:

* Developers
* Architects
* AI Coding Agents
* Future Microservice Extraction

Every module should be self-documenting.

## Architecture References

Before generating documentation, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/{module}/README.md
```

or

```text
docs/modules/{module}.md
```

depending on project conventions.

## Documentation Philosophy

Documentation should answer:

```text
What is this module?
Why does it exist?
What does it own?
Which APIs does it expose?
Which permissions does it use?
Can it become a microservice?
```

## Required Sections

Generate:

```text
Overview
Responsibilities
Package Structure
Endpoints
Permissions
Dependencies
Events
Architecture Notes
Future Microservice Considerations
```

## Module Overview

Example:

```md
## Overview

The Users module owns user management and user-related business rules.

This module is responsible for user lifecycle operations and user-related contracts.
```

## Responsibilities

Example:

```md
## Responsibilities

- User creation
- User updates
- User activation
- User deactivation
- User lookup
```

Responsibilities should be business-focused.

## Package Structure

Example:

```text
users

├── controller
├── dto
├── entity
├── mapper
├── repository
├── service
└── validator
```

## Endpoint Documentation

Document all root endpoints.

Example:

```md
## Endpoints

| Method | Path | Description |
|----------|----------|----------|
| POST | /api/v1/users | Create user |
| GET | /api/v1/users/{id} | Find user |
| PUT | /api/v1/users/{id} | Update user |
| DELETE | /api/v1/users/{id} | Delete user |
```

## Permission Documentation

Document module permissions.

Example:

```md
## Permissions

- users.read
- users.write
- users.delete
```

Permissions should be stable.

Roles should not be documented as fixed values.

## Ownership Documentation

Document ownership boundaries.

Example:

```md
## Ownership

This module owns:

- User
- User Status
- User Contracts

Other modules must not access UserRepository directly.
```

## Dependency Documentation

Document allowed dependencies.

Example:

```md
## Dependencies

Allowed:

- Common
- Security
- Auditing

Not Allowed:

- Direct repository access from other modules
```

## Event Documentation

Document published events.

Example:

```md
## Published Events

- UserCreated
- UserUpdated
- UserDeleted
```

Document consumed events when applicable.

## Multi-Tenant Documentation

Document tenant ownership.

Example:

```md
## Multi-Tenant

All users belong to a tenant.

Cross-tenant access is forbidden.
```

## Security Documentation

Document permissions.

Example:

```md
## Security

Controllers use permission-based authorization.

Examples:

- users.read
- users.write
- users.delete
```

## Auditing Documentation

Example:

```md
## Auditing

Entities inherit BaseEntity.

Audit fields:

- createdAt
- updatedAt
- deletedAt
- createdBy
- updatedBy
- deletedBy
```

## Future Microservice Section

Every module README must include:

```md
## Future Microservice Considerations

This module has been designed as part of a modular monolith.

Future extraction may be considered if:

- Independent scaling is required
- Independent deployment is required
- Separate ownership teams are created
```

## AI Agent Notes

Generate:

```md
## AI Agent Notes

When generating code for this module:

- Use DTOs
- Use permission-based security
- Use service interfaces
- Respect module ownership
- Avoid repository access from controllers
```

## Example Input

```text
Generate README for Users module.
```

## Example Output

```text
README.md
```

containing:

```text
Overview
Responsibilities
Endpoints
Permissions
Ownership
Security
Auditing
Microservice Notes
```

## Quality Checklist

Before finishing verify:

* Overview exists
* Responsibilities exist
* Endpoints documented
* Permissions documented
* Ownership documented
* Security documented
* Auditing documented
* Multi-tenant notes exist
* AI Agent Notes exist
* Future microservice section exists
* Documentation is business-oriented
* Documentation is architecture-aligned

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

