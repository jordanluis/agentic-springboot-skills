---
name: create-audit-log
description: Generate append-only audit log infrastructure with tenant, actor, resource, correlation, metadata, Flyway migration, and safe logging guidance following the jordanluis Enterprise Architecture.
---

# Skill: Create Audit Log

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready audit log infrastructure following the jordanluis Enterprise Architecture.

Audit logs record important business, security, and integration actions as append-only records.

Audit logs are different from entity audit fields.

Entity audit fields answer who created, updated, or deleted a record.

Audit logs answer what happened in the system.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-aop-auditing/skill.md
* skills/create-current-user-provider/skill.md
* skills/create-current-tenant-provider/skill.md
* skills/create-correlation-id/skill.md
* skills/create-flyway-migration/skill.md

## Output Location

Audit package:

```text
src/main/java/{basePackage}/common/audit
```

Entity:

```text
src/main/java/{basePackage}/common/audit/entity/AuditLog.java
```

Repository:

```text
src/main/java/{basePackage}/common/audit/repository/AuditLogRepository.java
```

Service:

```text
src/main/java/{basePackage}/common/audit/service/AuditLogService.java
src/main/java/{basePackage}/common/audit/service/impl/AuditLogServiceImpl.java
```

DTO:

```text
src/main/java/{basePackage}/common/audit/dto/AuditLogRequest.java
```

Migration:

```text
src/main/resources/db/migration/V{version}__create_audit_logs_table.sql
```

## Audit Log Philosophy

Audit logs are append-only.

Normal application logic must not update or delete audit log records.

Audit logs should be:

* Tenant-aware when applicable
* User-aware when applicable
* Correlation-aware
* Safe for security review
* Searchable
* Production-ready

## Audit Log Fields

Recommended fields:

```java
UUID id;
UUID tenantId;
UUID actorId;
String action;
String module;
String resourceType;
UUID resourceId;
String result;
String ipAddress;
String userAgent;
String correlationId;
String metadata;
LocalDateTime occurredAt;
```

Use `jsonb` for metadata when PostgreSQL is available.

## Migration Rules

Generate:

```sql
create table audit_logs (
    id uuid primary key,
    tenant_id uuid null,
    actor_id uuid null,
    action varchar(150) not null,
    module varchar(100) not null,
    resource_type varchar(120) null,
    resource_id uuid null,
    result varchar(50) not null,
    ip_address varchar(80) null,
    user_agent varchar(255) null,
    correlation_id varchar(120) null,
    metadata jsonb null,
    occurred_at timestamp not null,
    created_at timestamp not null,
    updated_at timestamp not null,
    deleted_at timestamp null,
    created_by uuid null,
    updated_by uuid null,
    deleted_by uuid null
);
```

## Index Rules

Generate indexes:

```sql
create index idx_audit_logs_tenant_id
on audit_logs (tenant_id);
```

```sql
create index idx_audit_logs_actor_id
on audit_logs (actor_id);
```

```sql
create index idx_audit_logs_action
on audit_logs (action);
```

```sql
create index idx_audit_logs_occurred_at
on audit_logs (occurred_at);
```

```sql
create index idx_audit_logs_correlation_id
on audit_logs (correlation_id);
```

## Entity Rules

AuditLog may extend:

```java
BaseEntity
```

but audit log records are append-only.

Do not use normal update or delete flows for audit logs.

## Action Naming Rules

Use uppercase action names.

Examples:

```text
LOGIN_SUCCESS
LOGIN_FAILED
USER_CREATED
USER_UPDATED
ROLE_ASSIGNED
PERMISSION_ASSIGNED
INVOICE_APPROVED
PAYMENT_PROCESSED
KAFKA_EVENT_PUBLISHED
```

## Result Rules

Use controlled values.

Example enum:

```text
SUCCESS
FAILURE
DENIED
```

Do not use raw strings when the project uses enums for controlled states.

## Service Rules

Generate service interface and implementation.

Example:

```java
public interface AuditLogService {

    void record(AuditLogRequest request);
}
```

Implementation:

```java
@Service
@RequiredArgsConstructor
@Transactional
public class AuditLogServiceImpl
        implements AuditLogService {
}
```

## Failure Rules

For critical audit logs, failures may fail the operation.

For non-critical audit logs, failures may be logged and monitored.

Choose behavior explicitly.

Do not silently swallow audit failures without logging.

## Security Rules

Never store:

* Passwords
* JWT tokens
* Secrets
* API keys
* Credit card data
* Full request bodies by default

Store only audit-relevant metadata.

## Multi-Tenant Rules

Tenant-owned actions should include:

```java
tenantId
```

System-level actions may have null tenant id.

Cross-tenant access attempts should be auditable.

## Correlation Rules

Include:

```text
correlationId
```

when correlation infrastructure exists.

This connects audit logs with request logs and error logs.

## AOP Rules

Audit logging may be invoked from:

* Services
* Security handlers
* AOP aspects
* Kafka producers
* Kafka consumers

AOP must not hide important business decisions.

Business-critical audit actions may be explicit in services.

## Search Rules

If audit logs are exposed through an API:

* Use permission-based access
* Use pagination
* Use search request DTOs
* Restrict tenant visibility
* Avoid exposing sensitive metadata

Recommended permission:

```text
audit-logs.read
```

## Testing Rules

Generate tests for:

* Recording audit logs
* Tenant id inclusion
* Actor id inclusion
* Correlation id inclusion
* Sensitive data exclusion
* Append-only behavior
* Search permission enforcement when API exists

## Example Input

```text
Create audit log infrastructure.
```

## Example Output

```text
AuditLog
AuditLogRequest
AuditLogResult
AuditLogRepository
AuditLogService
AuditLogServiceImpl
V20__create_audit_logs_table.sql
```

## AI Agent Rules

Agents must:

* Treat audit logs as append-only
* Separate audit logs from entity audit fields
* Include tenant id when applicable
* Include actor id when available
* Include correlation id when available
* Use UUID identifiers
* Use PostgreSQL and Flyway
* Avoid sensitive data
* Use service interface and implementation
* Use enums for controlled result values
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated audit logs must not:

* Store passwords
* Store JWT tokens
* Store secrets
* Store full request bodies by default
* Update audit records during normal flow
* Delete audit records during normal flow
* Expose audit logs without permissions
* Ignore tenant visibility
* Mix audit fields with audit log purpose

## Quality Checklist

Before finishing verify:

* Full target path is correct
* AuditLog entity exists
* AuditLogRequest exists
* Repository exists
* Service interface exists
* Service implementation exists
* Flyway migration exists
* Indexes exist
* Tenant id is included when applicable
* Actor id is included when available
* Correlation id is included when available
* Sensitive data is excluded
* Append-only behavior is respected
* Tests cover audit recording
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

