---
name: create-entity
description: Generate a JPA entity following the jordanluis Enterprise Architecture with UUID identity, BaseEntity inheritance, explicit columns, tenant awareness, soft delete compatibility, and Java 21 conventions.
---

# Skill: Create Entity

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate a production-ready JPA entity following the jordanluis Enterprise Architecture.

The generated entity must be compatible with:

* Spring Boot 3+
* Jakarta Persistence
* Jakarta Validation
* BaseEntity inheritance
* UUID identifiers
* Soft delete
* Auditing
* Multi-tenant systems
* Modular monolith architecture
* Future microservice extraction

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Input Required

The agent must ask for or infer:

* Module name
* Entity name
* Table name
* Fields
* Required fields
* Unique fields
* Relationships
* Enum fields
* Validation rules

## Default Assumptions

If not specified:

```text
Primary Key: UUID
Inheritance: BaseEntity
Table Name: snake_case plural
```

## Output

Generate:

```text
src/main/java/{basePackage}/{module}/entity/{EntityName}.java
```

## Base Entity Rules

All generated entities must extend:

```java
com.jordanluis.common.entity.BaseEntity
```

The following fields already exist in BaseEntity:

```java
id
createdAt
updatedAt
deletedAt
createdBy
updatedBy
deletedBy
```

Never generate these fields again.

Never generate:

```java
@Id
@GeneratedValue
@PrePersist
@PreUpdate
```

These responsibilities belong to BaseEntity.

## Entity Rules

Every entity must:

* Use @Entity
* Use @Table
* Use explicit @Column names
* Use private fields
* Use jakarta.persistence.*
* Use jakarta.validation.constraints.*
* Extend BaseEntity
* Use enums for controlled values
* Avoid business logic unless requested

## Lombok Rules

Use:

```java
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
```

## Column Rules

Always specify:

```java
@Column(name = "...")
```

Examples:

```java
@Column(name = "name", nullable = false, length = 120)
private String name;

@Column(name = "email", nullable = false, unique = true, length = 255)
private String email;
```

## Validation Rules

Required string:

```java
@NotBlank
```

Required non-string:

```java
@NotNull
```

Email:

```java
@Email
```

Length:

```java
@Size
```

Positive:

```java
@Positive
```

Positive or zero:

```java
@PositiveOrZero
```

## Supported Types

Strings:

```java
String
```

Numbers:

```java
Integer
Long
BigDecimal
Double
```

Dates:

```java
LocalDate
LocalDateTime
```

Boolean:

```java
Boolean
```

Enums:

```java
UserStatus
OrderStatus
InvoiceStatus
```

## Monetary Values

Always use:

```java
BigDecimal
```

Example:

```java
@Column(
    name = "amount",
    nullable = false,
    precision = 19,
    scale = 2
)
private BigDecimal amount;
```

## Enum Rules

Use:

```java
@Enumerated(EnumType.STRING)
```

Example:

```java
@NotNull
@Enumerated(EnumType.STRING)
@Column(name = "status", nullable = false)
private UserStatus status;
```

Never persist enum ordinals.

## Relationship Rules

Many-to-One:

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "user_id")
private User user;
```

One-to-Many:

```java
@OneToMany(mappedBy = "user")
private List<Order> orders;
```

Many-to-Many only when explicitly requested.

Prefer aggregate boundaries over excessive relationships.

## Multi-Tenant Rules

If tenant ownership exists:

```java
@Column(name = "tenant_id", nullable = false)
private UUID tenantId;
```

Do not generate tenant logic unless requested.

## Soft Delete Rules

Soft delete fields are inherited from BaseEntity.

Never generate:

```java
deletedAt
deletedBy
```

## Example Input

```text
Create Product entity.

Module: inventory

Fields:

name
String
required
max 120

sku
String
required
unique
max 50

price
BigDecimal
required
positive

active
Boolean
required

status
ProductStatus
required
enum
```

## Example Output

```java
package com.jordanluis.inventory.entity;

import com.jordanluis.common.entity.BaseEntity;
import com.jordanluis.inventory.enums.ProductStatus;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "products")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Product extends BaseEntity {

    @NotBlank
    @Size(max = 120)
    @Column(name = "name", nullable = false, length = 120)
    private String name;

    @NotBlank
    @Size(max = 50)
    @Column(name = "sku", nullable = false, unique = true, length = 50)
    private String sku;

    @NotNull
    @Positive
    @Column(
        name = "price",
        nullable = false,
        precision = 19,
        scale = 2
    )
    private BigDecimal price;

    @NotNull
    @Column(name = "active", nullable = false)
    private Boolean active;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private ProductStatus status;
}
```

## Quality Checklist

Before finishing verify:

* Entity extends BaseEntity
* No duplicate audit fields
* No duplicate id field
* Explicit table name exists
* Explicit column names exist
* Validation annotations are present
* BigDecimal used for monetary values
* Enums use EnumType.STRING
* No business logic inside entity
* No lifecycle methods duplicated
* Package name is correct
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

