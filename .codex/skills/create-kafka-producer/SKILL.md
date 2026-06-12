---
name: create-kafka-producer
description: Generate Kafka producers with integration event DTOs, topic constants, schema versioning, tenant context, stable keys, transaction guidance, and outbox recommendations.
---

# Skill: Create Kafka Producer

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Kafka producers following the jordanluis Enterprise Architecture.

Kafka producers publish integration events from module boundaries to asynchronous consumers while preserving tenant context, event contracts, observability, and future microservice extraction readiness.

Kafka must be used for asynchronous integration.

It must not be used to hide ordinary in-process service calls without a clear boundary.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-domain-event/skill.md
* skills/create-service/skill.md
* skills/create-flyway-migration/skill.md

## Output Location

Producer:

```text
src/main/java/{basePackage}/{module}/integration/kafka/producer/{EventName}Producer.java
```

Integration event:

```text
src/main/java/{basePackage}/{module}/integration/event/{EventName}.java
```

Kafka properties:

```text
src/main/resources/application.yml
```

Optional topic constants:

```text
src/main/java/{basePackage}/{module}/integration/kafka/constant/{ModuleName}KafkaTopics.java
```

Optional outbox support:

```text
src/main/java/{basePackage}/{module}/outbox
```

## Producer Philosophy

Kafka producers publish business facts to integration boundaries.

Use producers for:

* Notifications
* Reports
* Billing events
* Payment events
* Audit log streams
* Heavy operations
* Cross-module asynchronous workflows
* Future microservice integration

Do not use producers for simple synchronous reads.

## Topic Naming Rules

Use stable, descriptive topic names.

Recommended format:

```text
{module}.{event-name}.v{version}
```

Examples:

```text
users.user-created.v1
billing.invoice-generated.v1
payments.payment-processed.v1
inventory.stock-adjusted.v1
```

Avoid topic names based on class package names.

## Event Payload Rules

Kafka payloads must:

* Be DTO or event objects
* Use UUID identifiers
* Include tenant id when tenant-aware
* Include event id
* Include occurredAt
* Include schema version
* Avoid JPA entities
* Avoid secrets
* Avoid JWT tokens

Example:

```java
@Getter
@Builder
public class UserCreatedIntegrationEvent {

    private final UUID eventId;

    private final Integer schemaVersion;

    private final UUID tenantId;

    private final UUID userId;

    private final String email;

    private final LocalDateTime occurredAt;
}
```

## Producer Rules

Generate producer components using:

```java
@Component
@RequiredArgsConstructor
@Slf4j
```

Example:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class UserCreatedProducer {

    private final KafkaTemplate<String, UserCreatedIntegrationEvent> kafkaTemplate;

    public void publish(
            UserCreatedIntegrationEvent event) {

        kafkaTemplate.send(
            UsersKafkaTopics.USER_CREATED_V1,
            event.getTenantId().toString(),
            event
        );
    }
}
```

## Key Rules

Use stable Kafka keys.

Recommended keys:

```text
tenantId
aggregateId
```

Use tenant id when events should be ordered per tenant.

Use aggregate id when events should be ordered per aggregate.

Example:

```java
event.getUserId().toString()
```

## Service Integration Rules

Services may call a domain event publisher or outbox writer.

Avoid publishing directly from controllers.

Example:

```java
userCreatedProducer.publish(
    UserCreatedIntegrationEvent.builder()
        .eventId(UUID.randomUUID())
        .schemaVersion(1)
        .tenantId(entity.getTenantId())
        .userId(entity.getId())
        .email(entity.getEmail())
        .occurredAt(LocalDateTime.now())
        .build()
);
```

## Transaction Rules

Publishing must respect database transaction boundaries.

For non-critical events:

```text
publish after successful service operation
```

For critical integration events:

```text
use outbox pattern
```

Do not assume Kafka send and database commit are atomic.

## Outbox Rules

Use outbox when event delivery must be reliable.

Recommended flow:

```text
Service transaction
 ↓
Persist aggregate
 ↓
Persist outbox event
 ↓
Commit
 ↓
Background publisher sends to Kafka
 ↓
Mark outbox event published
```

Outbox avoids losing events when Kafka is temporarily unavailable.

## Error Handling Rules

Producer errors must be logged with:

* topic
* event id
* tenant id
* aggregate id
* exception type

Never log:

* passwords
* tokens
* secrets
* sensitive payloads

## Configuration Rules

Use Spring Boot Kafka configuration.

Example:

```yaml
spring:
  kafka:
    bootstrap-servers: ${KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
```

Configuration values must be environment-driven.

## Security Rules

Kafka producers must not:

* Check permissions
* Parse JWT
* Read SecurityContext directly
* Include authorities in payloads

If actor information is needed, use:

```java
CurrentUserProvider
```

inside services or event factories.

## Multi-Tenant Rules

Tenant-owned events must include:

```java
UUID tenantId
```

The Kafka key or headers may include tenant id.

Do not publish cross-tenant payloads from ordinary tenant operations.

## Header Rules

When useful, include headers:

```text
eventId
tenantId
eventType
schemaVersion
correlationId
```

Prefer simple payload fields first.

Use headers for infrastructure routing and observability.

## Example Input

```text
Create Kafka producer for UserCreated event.
```

## Example Output

```text
UserCreatedIntegrationEvent.java
UsersKafkaTopics.java
UserCreatedProducer.java
application.yml Kafka producer configuration
Optional outbox recommendation
```

## AI Agent Rules

Agents must:

* Generate integration event DTOs
* Use stable topic constants
* Use `KafkaTemplate`
* Use String keys
* Include tenant id by default
* Include event id and schema version
* Avoid exposing entities
* Avoid sensitive payload data
* Publish outside controllers
* Consider transaction boundaries
* Recommend outbox for critical events
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated Kafka producers must not:

* Publish JPA entities
* Hardcode environment-specific bootstrap servers
* Publish from controllers
* Parse JWT tokens
* Check permissions
* Log secrets
* Ignore tenant context
* Assume database commit and Kafka send are atomic
* Use role-based authorization

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Producer class exists
* Integration event exists
* Topic constant exists
* Payload includes event id
* Payload includes schema version
* Payload includes tenant id when required
* Kafka key is stable
* JPA entities are not published
* Sensitive data is excluded
* Transaction boundary is addressed
* Outbox is recommended when required
* Configuration is environment-driven
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

