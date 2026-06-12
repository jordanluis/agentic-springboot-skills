# Module Architecture

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

This document defines how business modules should be designed in enterprise Spring Boot applications.

The goal is to build a modular monolith that can evolve naturally into a microservice architecture when business growth, scale, or operational requirements justify the change.

## 1. Philosophy

The preferred architecture is:

```text
Modular Monolith First
Microservices Later
```

Microservices are not the starting point.

A well-designed modular monolith is simpler to:

* Develop
* Deploy
* Debug
* Test
* Operate

Modules must be designed so that they can become independent microservices in the future without requiring major redesign.

## 2. What Is a Module

A module represents a business capability.

Examples:

```text
Auth
Users
Roles
Tenants
Inventory
Products
Stock
Purchases
Sales
Customers
Billing
Notifications
Reports
```

A module owns:

* Controllers
* DTOs
* Services
* Entities
* Repositories
* Mappers
* Enums
* Business rules

A module must not depend directly on another module's internal implementation.

## 3. Module Ownership

Every module owns its data.

Example:

```text
Users Module
└── owns User entity

Inventory Module
└── owns Stock entity

Billing Module
└── owns Invoice entity
```

Other modules should not manipulate another module's entities directly.

Communication should happen through contracts.

## 4. Module Structure

Recommended structure:

```text
com.jordanluis.inventory

├── config
├── constant
├── controller
├── dto
│   ├── request
│   └── response
├── entity
├── enums
├── exception
├── mapper
├── repository
├── service
│   └── impl
└── validator
```

Every module follows the same structure.

Consistency is preferred over creativity.

## 5. Module Dependencies

Allowed:

```text
Controller
    ↓
Service
    ↓
Repository
```

Not allowed:

```text
Controller
    ↓
Repository
```

Not allowed:

```text
Repository
    ↓
Service
```

Not allowed:

```text
Entity
    ↓
Controller
```

Dependencies must flow in one direction.

## 6. Cross Module Communication

Modules should communicate through service contracts.

Example:

```java
public interface UserLookupService {

    UserSummaryResponse findById(UUID id);
}
```

Inventory should not access UserRepository directly.

Instead:

```text
Inventory
    ↓
UserLookupService
    ↓
Users Module
```

This makes extraction to microservices easier.

## 7. Shared Components

Only truly shared components belong in common packages.

Examples:

```text
BaseEntity
ApiResponse
ErrorResponse
Exceptions
Security
AOP
Audit Infrastructure
Utilities
```

Business logic must never live in common.

Bad:

```text
common.user
common.inventory
common.billing
```

Good:

```text
common.entity
common.security
common.audit
common.exception
```

## 8. Module Boundaries

Each module must expose only what other modules need.

Public:

```text
DTOs
Service Contracts
Events
```

Private:

```text
Repositories
Entities
Internal Services
```

Internal implementation should remain hidden.

## 9. Future Microservice Extraction

A module should be extractable if:

* Independent scaling is required
* Independent deployment is required
* Different teams own the module
* Workload becomes heavy
* Availability requirements differ

Examples:

```text
Notifications
Reports
Payments
Billing
Document Processing
Machine Learning
```

These are common extraction candidates.

## 10. Heavy Operations

Heavy operations should be isolated.

Examples:

```text
PDF generation
Excel exports
Report generation
Mass imports
Mass notifications
Machine learning jobs
Video processing
```

Prefer asynchronous execution.

Possible solutions:

```text
Kafka
RabbitMQ
Scheduled Jobs
Background Workers
```

Modules should not block user requests for long-running tasks.

## 11. Module Security

Permissions belong to modules.

Examples:

```text
users.read
users.write
users.delete

inventory.read
inventory.write

billing.read
billing.write
```

Controllers enforce permissions.

Services assume authorization has already been verified.

## 12. Module Events

Modules may publish domain events.

Examples:

```text
UserCreated
InvoiceGenerated
StockUpdated
PaymentProcessed
```

Events reduce coupling between modules.

Events should represent business facts.

Not commands.

Good:

```text
UserCreated
```

Bad:

```text
CreateUser
```

## 13. Transaction Boundaries

Transactions belong in services.

Controllers should never define transactions.

Repositories should never define business transactions.

Example:

```java
@Transactional
public UserResponse create(CreateUserRequest request) {
}
```

## 14. Multi-Tenant Design

When multi-tenancy exists:

Each module must respect tenant boundaries.

Examples:

```text
Users
Inventory
Sales
Billing
```

must operate only on tenant-owned data.

Tenant resolution should be centralized.

Modules should not implement tenant detection independently.

## 15. Agentic Development Rules

AI coding agents must generate modules that:

* Respect module ownership
* Respect module boundaries
* Avoid direct cross-module repository access
* Keep business logic in services
* Use DTOs
* Use service contracts
* Remain extractable to microservices
* Follow the standard package structure

## 16. Quality Checklist

Before generating a module verify:

* Module represents a business capability
* Controllers use DTOs
* Services use interfaces
* Repositories are private to the module
* No direct cross-module repository access exists
* Business logic is not placed in controllers
* Module boundaries are respected
* Permissions follow module naming
* Transactions exist in services
* Heavy operations are isolated
* Module can be extracted into a microservice later
* Code compiles with Spring Boot 3+


---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 jordanluis@gmail.com