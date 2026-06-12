---
name: create-outbox-pattern
description: Generate transactional outbox pattern infrastructure for reliable Kafka integration events with PostgreSQL jsonb payloads, retries, status tracking, Flyway migration, and tenant-aware publishing.
---

# Skill: Create Outbox Pattern

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready outbox pattern infrastructure following the jordanluis Enterprise Architecture.

The outbox pattern reliably publishes integration events after database state changes without assuming the database transaction and Kafka publish are atomic.

Use this skill for critical domain events, Kafka integration, asynchronous module boundaries, and future microservice extraction.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-domain-event/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md
* skills/create-flyway-migration/skill.md
* skills/create-service/skill.md

## Output Location

Outbox package:

```text
src/main/java/{basePackage}/common/outbox
```

or module-owned outbox:

```text
src/main/java/{basePackage}/{module}/outbox
```

Entity:

```text
src/main/java/{basePackage}/common/outbox/entity/OutboxEvent.java
```

Repository:

```text
src/main/java/{basePackage}/common/outbox/repository/OutboxEventRepository.java
```

Service:

```text
src/main/java/{basePackage}/common/outbox/service/OutboxEventService.java
src/main/java/{basePackage}/common/outbox/service/impl/OutboxEventServiceImpl.java
```

Publisher:

```text
src/main/java/{basePackage}/common/outbox/publisher/OutboxEventPublisher.java
```

Migration:

```text
src/main/resources/db/migration/V{version}__create_outbox_events_table.sql
```

## Outbox Philosophy

A business transaction should persist both:

```text
aggregate change
outbox event
```

in the same database transaction.

A background publisher later sends outbox events to Kafka.

This prevents losing events when Kafka is unavailable after the database commit.

## When To Use

Use outbox for:

* Payment processed events
* Invoice approved events
* Stock reserved events
* User security events
* Audit-critical integrations
* Cross-module events that must not be lost
* Future microservice boundaries

Do not require outbox for low-value best-effort notifications unless requested.

## Outbox Table Rules

Generate:

```sql
create table outbox_events (
    id uuid primary key,
    tenant_id uuid null,
    aggregate_type varchar(120) not null,
    aggregate_id uuid not null,
    event_type varchar(150) not null,
    topic varchar(200) not null,
    payload jsonb not null,
    status varchar(50) not null,
    attempts integer not null,
    last_error text null,
    occurred_at timestamp not null,
    published_at timestamp null,
    created_at timestamp not null,
    updated_at timestamp not null,
    deleted_at timestamp null,
    created_by uuid null,
    updated_by uuid null,
    deleted_by uuid null
);
```

Use PostgreSQL `jsonb` for payload.

## Index Rules

Generate indexes:

```sql
create index idx_outbox_events_status
on outbox_events (status);
```

```sql
create index idx_outbox_events_status_occurred
on outbox_events (status, occurred_at);
```

```sql
create index idx_outbox_events_tenant_id
on outbox_events (tenant_id);
```

## Entity Rules

OutboxEvent must extend:

```java
BaseEntity
```

Fields:

```java
UUID tenantId;
String aggregateType;
UUID aggregateId;
String eventType;
String topic;
String payload;
OutboxEventStatus status;
Integer attempts;
String lastError;
LocalDateTime occurredAt;
LocalDateTime publishedAt;
```

Use enum:

```java
PENDING
PUBLISHED
FAILED
```

## Service Rules

Business services write outbox events inside the same transaction as aggregate changes.

Example:

```java
invoiceRepository.save(invoice);

outboxEventService.save(
    OutboxEventRequest.builder()
        .tenantId(invoice.getTenantId())
        .aggregateType("Invoice")
        .aggregateId(invoice.getId())
        .eventType("InvoiceApproved")
        .topic("billing.invoice-approved.v1")
        .payload(payload)
        .occurredAt(LocalDateTime.now())
        .build()
);
```

## Publisher Rules

Publisher reads pending events and sends them to Kafka.

Use:

```java
@Scheduled
```

or a dedicated worker.

Example:

```java
@Scheduled(fixedDelayString = "${outbox.publisher.delay:5000}")
public void publishPendingEvents() {
}
```

Do not publish unlimited rows per run.

Use batch size.

## Transaction Rules

Outbox save must be part of the business transaction.

Publisher updates event status in its own transaction.

Do not mark an event as published before Kafka send succeeds.

## Retry Rules

Track:

```text
attempts
last_error
status
```

Permanent failures should become:

```text
FAILED
```

after max attempts.

Configuration:

```text
outbox.publisher.max-attempts
outbox.publisher.batch-size
outbox.publisher.delay
```

## Payload Rules

Payload must be an integration event DTO serialized to JSON.

Payload must include:

* event id
* schema version
* tenant id when required
* aggregate id
* occurredAt

Do not serialize JPA entities.

## Multi-Tenant Rules

Tenant-owned outbox events must include:

```java
tenantId
```

Publisher logs should include tenant id.

Do not mix tenant-specific payloads without tenant context.

## Security Rules

Outbox payloads must not include:

* Passwords
* JWT tokens
* Secrets
* API keys
* Sensitive data not required by consumers

## Cleanup Rules

Do not physically delete outbox events by default.

Retention policies may archive or purge old published events only when explicitly required.

Use a separate retention migration or scheduled job.

## Testing Rules

Generate tests for:

* Business transaction writes outbox event
* Outbox event is not written when transaction rolls back
* Publisher sends pending event
* Publisher marks event as published
* Publisher records failure
* Max attempts changes status to failed
* Payload excludes entities and secrets

## Example Input

```text
Create outbox pattern for invoice approved events.
```

## Example Output

```text
OutboxEvent
OutboxEventStatus
OutboxEventRepository
OutboxEventService
OutboxEventServiceImpl
OutboxEventPublisher
V15__create_outbox_events_table.sql
```

## AI Agent Rules

Agents must:

* Use outbox for reliable integration events
* Save outbox events in the business transaction
* Publish from background worker or scheduler
* Use Kafka producer for actual publishing
* Use JSON payloads
* Use UUID identifiers
* Include tenant id when required
* Track attempts and failures
* Avoid serializing entities
* Avoid sensitive payloads
* Use PostgreSQL and Flyway
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated outbox pattern must not:

* Assume database commit and Kafka send are atomic
* Serialize JPA entities
* Store JWT tokens
* Store secrets
* Publish unlimited batches
* Mark events published before successful send
* Physically delete events by default
* Ignore tenant context
* Skip Flyway migration

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Outbox table migration exists
* Outbox entity exists
* Status enum exists
* Repository exists
* Service exists
* Publisher exists
* Payload is JSON
* UUID identifiers are used
* Tenant id exists when required
* Attempts are tracked
* Failures are tracked
* Batch size is bounded
* Sensitive data is excluded
* Integration tests cover transaction behavior
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

