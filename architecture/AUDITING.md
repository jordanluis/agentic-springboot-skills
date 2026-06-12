# Auditing Architecture

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

This document defines the auditing strategy I use when building enterprise Spring Boot applications and AI-assisted development workflows.

The goal is to keep audit logic consistent, centralized, and separated from business logic.

## 1. Purpose

Auditing must answer these questions:

* Who created the record?
* Who updated the record?
* Who deleted the record?
* When was the record created?
* When was the record updated?
* When was the record deleted?

Audit data is part of the technical infrastructure of the application and should not be duplicated across services.

## 2. Base Entity Audit Fields

All auditable entities must extend:

```java
com.jordanluis.common.entity.BaseEntity
```

The base entity provides:

```java
protected UUID id;
protected LocalDateTime createdAt;
protected LocalDateTime updatedAt;
protected LocalDateTime deletedAt;
protected UUID createdBy;
protected UUID updatedBy;
protected UUID deletedBy;
```

## 3. Timestamp Auditing

Timestamps are handled by JPA lifecycle methods in `BaseEntity`.

On insert:

```java
@PrePersist
protected void onCreate() {

    LocalDateTime now = LocalDateTime.now();

    this.createdAt = now;
    this.updatedAt = now;
}
```

On update:

```java
@PreUpdate
protected void onUpdate() {

    this.updatedAt = LocalDateTime.now();
}
```

Services must not manually set `createdAt` or `updatedAt` unless there is a specific technical reason.

## 4. User Auditing

User audit fields are:

```java
createdBy
updatedBy
deletedBy
```

These fields should be populated from the authenticated user context.

The preferred source is:

```text
SecurityContextHolder
```

or a dedicated abstraction such as:

```java
CurrentUserProvider
```

Recommended interface:

```java
public interface CurrentUserProvider {

    UUID getCurrentUserId();

    boolean isAuthenticated();
}
```

Business services should not know how the user is extracted from the security token.

## 5. Recommended Audit Strategy

The recommended auditing strategy is:

* `createdAt` and `updatedAt` are handled by `BaseEntity`.
* `createdBy`, `updatedBy`, and `deletedBy` are handled by infrastructure code.
* Business services should not duplicate audit logic.
* Soft delete operations may explicitly set `deletedBy` and `deletedAt` through a reusable audit helper or domain operation.
* Audit implementation must be consistent across modules.

## 6. AOP-Based Auditing

AOP may be used to centralize audit behavior for write operations.

Recommended targets:

* Create operations
* Update operations
* Delete operations
* Soft delete operations

Possible annotations:

```java
@AuditableCreate
@AuditableUpdate
@AuditableDelete
```

Example:

```java
@AuditableCreate
@Transactional
public UserResponse create(CreateUserRequest request) {
    ...
}
```

The auditing aspect may:

* Read the current user from `CurrentUserProvider`
* Set `createdBy` on new entities
* Set `updatedBy` on modified entities
* Set `deletedBy` on soft-deleted entities
* Avoid overriding audit fields when not appropriate

## 7. Audit Aspect Rules

Audit aspects must:

* Be infrastructure-level components
* Avoid business decisions
* Avoid changing business data
* Only modify audit metadata
* Fail safely when no authenticated user exists
* Be easy to disable in tests when needed
* Avoid logging sensitive data

Audit aspects must not:

* Replace service-level business validation
* Hide important business rules
* Perform database queries unless strictly necessary
* Create circular dependencies with services

## 8. Soft Delete Auditing

Soft delete must use:

```java
deletedAt
deletedBy
```

from `BaseEntity`.

Recommended service logic:

```java
entity.setDeletedAt(LocalDateTime.now());
entity.setDeletedBy(currentUserProvider.getCurrentUserId());
repository.save(entity);
```

For repeated soft delete behavior, use a reusable component:

```java
SoftDeleteHandler
```

Recommended interface:

```java
public interface SoftDeleteHandler {

    void markDeleted(BaseEntity entity);
}
```

## 9. Audit Log vs Audit Fields

Audit fields and audit logs are different concerns.

Audit fields answer:

```text
Who created, updated, or deleted this record?
```

Audit logs answer:

```text
What action happened in the system?
```

Audit fields belong to the entity.

Audit logs may be stored separately in an `audit_log` table or sent to an external system.

## 10. Audit Log Events

Audit log events may include:

* actorId
* action
* module
* resourceType
* resourceId
* timestamp
* result
* ipAddress
* userAgent
* correlationId

Example actions:

```text
USER_CREATED
USER_UPDATED
USER_DELETED
ROLE_ASSIGNED
PAYMENT_PROCESSED
INVOICE_CANCELLED
```

## 11. Audit Log Entity

If persistent audit logs are required, use a dedicated entity such as:

```java
AuditLog
```

Recommended fields:

```java
UUID actorId;
String action;
String module;
String resourceType;
UUID resourceId;
String result;
String ipAddress;
String userAgent;
String correlationId;
LocalDateTime occurredAt;
```

Audit log entries should be append-only.

Do not update or delete audit log records during normal application execution.

## 12. Correlation ID

Every request should have a correlation ID.

The correlation ID helps connect:

* Request logs
* Service logs
* Error logs
* Audit logs
* External integration logs

Recommended header:

```text
X-Correlation-ID
```

If the client does not provide one, the application should generate it.

## 13. Security Context

Auditing depends on a reliable security context.

The security layer should expose:

* current user id
* username or email when needed
* authorities
* tenant id when applicable
* authentication status

Audit code should depend on abstractions, not directly on JWT parsing logic.

## 14. Multi-Tenant Auditing

For multi-tenant systems, audit records should include tenant context when applicable.

Recommended tenant fields:

```java
tenantId
```

Audit logs should include tenant ID if the action belongs to a tenant.

Tenant resolution should be centralized and not duplicated inside services.

## 15. Failure Handling

Audit failures should be handled carefully.

For audit fields:

* Failure should usually fail the operation if required audit metadata cannot be set.

For audit logs:

* Critical audit logs may fail the operation.
* Non-critical audit logs may be sent asynchronously.
* Asynchronous audit log failures must be logged and monitored.

## 16. Agentic Development Rules

AI coding agents must follow these auditing rules.

Agents must:

* Use `BaseEntity` for auditable entities
* Avoid generating duplicate audit fields
* Avoid setting `createdAt` and `updatedAt` manually in services
* Use `CurrentUserProvider` when user identity is required
* Prefer centralized audit components over duplicated service code
* Use soft delete by default when deleting domain records
* Include correlation ID support when generating audit logging infrastructure
* Avoid exposing sensitive information in audit logs

## 17. Quality Checklist

Before finishing auditing-related code, verify:

* Entity extends `BaseEntity`
* Audit fields are not duplicated
* Timestamp audit is not duplicated in services
* Current user access is abstracted
* Soft delete sets `deletedAt`
* Soft delete sets `deletedBy` when user context exists
* Audit logs are append-only
* Correlation ID is included when applicable
* Sensitive data is not logged
* Multi-tenant context is included when applicable
* Code compiles with Spring Boot 3+


---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 jordanluis@gmail.com