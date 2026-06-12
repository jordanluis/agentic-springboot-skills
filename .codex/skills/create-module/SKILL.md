---
name: create-module
description: Generate a Spring Boot business module structure with config, constants, controllers, DTOs, entities, mappers, repositories, services, validators, permissions, and microservice-ready boundaries.
---

# Skill: Create Module

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a new Spring Boot business module following the jordanluis Enterprise Architecture.

This skill creates the base package structure, configuration classes, permission constants, service contracts, and documentation required for a module that can live inside a modular monolith today and be extracted into a microservice later.

## When to Use

Use this skill when the user asks to create a new business module such as:

* Auth
* Users
* Roles
* Tenants
* Inventory
* Products
* Stock
* Sales
* Purchases
* Billing
* Payments
* Notifications
* Reports

## Architecture References

Before generating code, the agent must follow:

* `architecture/ARCHITECTURE.md`
* `architecture/MODULES.md`
* `architecture/SECURITY.md`
* `architecture/AUDITING.md`

## Input Required

The agent must ask for or infer:

* Module name
* Base package
* Main endpoint path
* Required permissions
* Whether the module is tenant-aware
* Whether the module has heavy operations
* Whether the module may be extracted as a microservice later

## Default Assumptions

If the user does not provide details, use:

```text
basePackage = com.jordanluis
tenantAware = true
apiBasePath = /api/v1
microserviceReady = true
```

## Output Structure

Generate the following structure:

```text
src/main/java/{basePackage}/{module}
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

## Required Files

The generated module must include:

```text
{Module}ApplicationConfig.java
{Module}Permissions.java
{Module}Service.java
{Module}ServiceImpl.java
README.md
```

## Naming Rules

For a module named `inventory`, generate:

```text
InventoryApplicationConfig
InventoryPermissions
InventoryService
InventoryServiceImpl
```

For a module named `users`, generate:

```text
UsersApplicationConfig
UsersPermissions
UsersService
UsersServiceImpl
```

Use PascalCase for class names.

Use lowercase package names.

## Package Example

For:

```text
module = inventory
basePackage = com.jordanluis
```

Use:

```text
com.jordanluis.inventory
```

## Application Config Rules

Each module must define its own `ApplicationConfig`.

Endpoint paths belong to the owning module or microservice.

Do not place business endpoint paths in shared common libraries.

Example:

```java
package com.jordanluis.inventory.config;

public final class ApplicationConfig {

    public static final String API_BASE_PATH = "/api/v1";
    public static final String INVENTORY_PATH = API_BASE_PATH + "/inventory";
    public static final String STOCK_PATH = API_BASE_PATH + "/stock";

    private ApplicationConfig() {
    }
}
```

## Permission Rules

Each module must define stable permission constants.

Permissions must be used by controllers through `@PreAuthorize`.

Roles must not be hardcoded.

Example:

```java
package com.jordanluis.inventory.constant;

public final class InventoryPermissions {

    public static final String INVENTORY_READ = "inventory.read";
    public static final String INVENTORY_WRITE = "inventory.write";
    public static final String INVENTORY_DELETE = "inventory.delete";

    private InventoryPermissions() {
    }
}
```

## Controller Rules

The module may include an empty controller only if requested.

Controllers must:

* Use DTOs
* Use `@PreAuthorize`
* Use path constants from `ApplicationConfig`
* Delegate business logic to services
* Avoid repository access
* Avoid exposing entities

Example:

```java
package com.jordanluis.inventory.controller;

import com.jordanluis.inventory.config.ApplicationConfig;
import com.jordanluis.inventory.constant.InventoryPermissions;
import com.jordanluis.inventory.service.InventoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(ApplicationConfig.INVENTORY_PATH)
@RequiredArgsConstructor
public class InventoryController {

    private final InventoryService inventoryService;
}
```

## Service Rules

Every module must generate a service interface and implementation.

The service interface defines the module contract.

Example:

```java
package com.jordanluis.inventory.service;

public interface InventoryService {
}
```

The implementation must use:

```java
@Service
@RequiredArgsConstructor
@Transactional
```

Example:

```java
package com.jordanluis.inventory.service.impl;

import com.jordanluis.inventory.service.InventoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional
public class InventoryServiceImpl implements InventoryService {
}
```

## Repository Rules

Repositories are private to the module.

Other modules must not access this module's repositories directly.

Cross-module access must happen through service contracts or events.

## DTO Rules

DTO folders must exist even if no DTOs are generated yet.

Use:

```text
dto/request
dto/response
```

Controllers must never expose entities directly.

## Entity Rules

Entities generated inside the module must extend:

```java
com.jordanluis.common.entity.BaseEntity
```

Do not generate entities in this skill unless explicitly requested.

Entity generation belongs to the `create-entity` skill.

## Multi-Tenant Rules

Modules are tenant-aware by default.

Generated module documentation must mention whether tenant isolation applies.

Tenant resolution must be centralized.

Business services must not parse JWT tokens directly.

## Heavy Operation Rules

If the module contains heavy operations, the agent must recommend asynchronous boundaries.

Examples:

* Report generation
* File import
* File export
* Billing processing
* Payment processing
* Notification dispatching
* Machine learning jobs

Recommended patterns:

* Kafka events
* Background workers
* Scheduled jobs
* Dedicated extractable module

## Module README

Generate a module-level `README.md`.

Example:

```md
# Inventory Module

Part of the jordanluis Enterprise Architecture.

## Purpose

The inventory module owns inventory-related operations and business rules.

## Responsibilities

- Inventory management
- Stock tracking
- Inventory permissions
- Inventory service contracts

## Package

com.jordanluis.inventory

## Endpoints

- /api/v1/inventory
- /api/v1/stock

## Permissions

- inventory.read
- inventory.write
- inventory.delete

## Architecture Notes

This module is designed as part of a modular monolith and can be extracted into a microservice if independent scaling or deployment becomes necessary.
```

## Example Input

```text
Create an inventory module.

Base package: com.jordanluis
Main paths:
- /inventory
- /stock

Permissions:
- inventory.read
- inventory.write
- inventory.delete

Tenant-aware: yes
Microservice-ready: yes
```

## Example Output

```text
src/main/java/com/jordanluis/inventory
├── config
│   └── ApplicationConfig.java
├── constant
│   └── InventoryPermissions.java
├── controller
│   └── InventoryController.java
├── dto
│   ├── request
│   └── response
├── entity
├── enums
├── exception
├── mapper
├── repository
├── service
│   ├── InventoryService.java
│   └── impl
│       └── InventoryServiceImpl.java
└── validator
```

## Quality Checklist

Before finishing, verify:

* Module package uses lowercase naming
* Class names use PascalCase
* `ApplicationConfig` exists inside the module
* Business paths are not placed in common libraries
* Permission constants are generated
* Permissions use `{module}.{action}` format
* Service interface exists
* Service implementation exists
* Service implementation uses `@Service`
* Service implementation uses `@RequiredArgsConstructor`
* Transaction boundaries are in the service layer
* DTO folders exist
* Controller does not access repositories
* Controller does not contain business logic
* Module is tenant-aware by default
* Module can be extracted into a microservice later
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

