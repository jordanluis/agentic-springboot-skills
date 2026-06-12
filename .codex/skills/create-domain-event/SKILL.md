---
name: create-domain-event
description: Generate domain events as past-tense business facts with UUID event IDs, tenant context, actor context, timestamps, transaction guidance, and microservice-ready contracts.
---

# Skill: Create Domain Event

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready domain events following the jordanluis Enterprise Architecture.

Domain events represent business facts that already happened inside a module.

Events reduce coupling between modules and prepare the modular monolith for future microservice extraction.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-service/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md
* skills/create-aop-auditing/skill.md

## Output Location

Domain event:

```text
src/main/java/{basePackage}/{module}/event/{EventName}.java
```

Optional event publisher:

```text
src/main/java/{basePackage}/{module}/event/publisher/{ModuleName}EventPublisher.java
```

Optional event handler:

```text
src/main/java/{basePackage}/{module}/event/handler/{EventName}Handler.java
```

Optional integration event:

```text
src/main/java/{basePackage}/{module}/integration/event/{EventName}.java
```

## Event Philosophy

Events describe facts.

Good:

```text
UserCreated
InvoiceGenerated
PaymentProcessed
StockReserved
```

Bad:

```text
CreateUser
GenerateInvoice
ProcessPayment
ReserveStock
```

Commands ask for work.

Events state that work already happened.

## Domain Event Rules

Domain events must:

* Be immutable when possible
* Use UUID identifiers
* Include tenant context when tenant-aware
* Include actor context when useful
* Include occurrence timestamp
* Avoid exposing entities
* Avoid lazy-loaded relationships
* Use DTO-friendly primitive values
* Be serializable when used for integration

## Minimum Fields

Recommended fields:

```java
UUID eventId;
UUID tenantId;
UUID aggregateId;
UUID actorId;
LocalDateTime occurredAt;
```

Example:

```java
@Getter
@Builder
public class UserCreatedEvent {

    private final UUID eventId;

    private final UUID tenantId;

    private final UUID userId;

    private final UUID actorId;

    private final LocalDateTime occurredAt;
}
```

## Naming Rules

Use past tense names.

Examples:

```text
UserCreatedEvent
UserUpdatedEvent
UserDeletedEvent
InvoiceGeneratedEvent
PaymentProcessedEvent
StockAdjustedEvent
```

Avoid command names.

## Package Rules

Internal domain events belong to:

```text
{module}/event
```

Integration events intended for Kafka or external boundaries may belong to:

```text
{module}/integration/event
```

Keep event ownership inside the module that owns the business fact.

## Publication Rules

Events should be published from the service layer after business validation succeeds.

Example:

```java
User entity =
    userRepository.save(user);

eventPublisher.publish(
    UserCreatedEvent.builder()
        .eventId(UUID.randomUUID())
        .tenantId(entity.getTenantId())
        .userId(entity.getId())
        .actorId(currentUserProvider.getCurrentUserId())
        .occurredAt(LocalDateTime.now())
        .build()
);
```

Do not publish events from controllers.

## Transaction Rules

Event publication must respect transaction boundaries.

For in-process events, prefer:

```java
@TransactionalEventListener
```

when handlers should run after commit.

Example:

```java
@TransactionalEventListener(
    phase = TransactionPhase.AFTER_COMMIT
)
public void handle(UserCreatedEvent event) {
}
```

For Kafka integration events, publish after the state change is committed or use an outbox pattern when reliability is required.

## Outbox Rules

For critical integration events, recommend an outbox pattern.

Use outbox when:

* Event loss is unacceptable
* External systems must receive the event
* Kafka publishing must be retried safely
* The business transaction and event publication must be coordinated

Outbox records should include:

```text
id
tenant_id
aggregate_type
aggregate_id
event_type
payload
status
occurred_at
published_at
created_at
```

## Multi-Tenant Rules

Tenant-owned events must include:

```java
UUID tenantId
```

Do not infer tenant context inside consumers by parsing unrelated payload fields.

Tenant context must be explicit.

## Security Rules

Events must not contain:

* Passwords
* JWT tokens
* Secrets
* Full security context
* Unnecessary personal data

Use:

```java
UUID actorId
```

when the event needs to identify who performed the action.

## DTO Rules

Events must not expose JPA entities.

Bad:

```java
private User user;
```

Good:

```java
private UUID userId;
private String email;
private UserStatus status;
```

Include only fields required by consumers.

## Module Boundary Rules

Events may cross module boundaries.

Repositories must not.

Good:

```text
Billing
 ↓ publishes
InvoiceGeneratedEvent
 ↓ consumed by
Notifications
```

Bad:

```text
Notifications
 ↓
InvoiceRepository
```

## Versioning Rules

Integration events should be versioned when they may be consumed outside the module.

Example:

```java
private final Integer schemaVersion;
```

Topic naming may include version:

```text
billing.invoice-generated.v1
```

## Example Input

```text
Create domain event for UserCreated.
```

## Example Output

```text
UserCreatedEvent.java
UserEventPublisher.java
Optional UserCreatedEventHandler.java
```

## AI Agent Rules

Agents must:

* Generate events as business facts
* Use past tense names
* Include UUID identifiers
* Include tenant id by default for tenant-owned domains
* Include occurredAt
* Avoid exposing entities
* Avoid sensitive data
* Publish from services or domain event publishers
* Respect transaction boundaries
* Recommend outbox for reliable integration publishing
* Keep events owned by the source module
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated domain events must not:

* Be command objects
* Contain JPA entities
* Depend on controllers
* Access repositories
* Parse JWT tokens
* Check permissions
* Include passwords or secrets
* Cross tenant boundaries implicitly
* Replace service business logic

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Event name is past tense
* Event contains UUID identifiers
* Event contains tenant id when required
* Event contains occurredAt
* Event does not expose entities
* Event avoids sensitive data
* Publisher is in the service or event layer
* Transaction boundary is considered
* Outbox is recommended for critical integration events
* Module ownership is respected
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

