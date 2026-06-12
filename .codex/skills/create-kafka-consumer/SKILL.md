---
name: create-kafka-consumer
description: Generate Kafka consumers with thin listener classes, integration event DTOs, service delegation, tenant context, idempotency, retry, dead-letter, and safe logging guidance.
---

# Skill: Create Kafka Consumer

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Kafka consumers following the jordanluis Enterprise Architecture.

Kafka consumers receive integration events from asynchronous boundaries and delegate business work to services while preserving tenant context, idempotency, observability, and module ownership.

Consumers must be thin.

Business logic belongs in services.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-domain-event/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-service/skill.md
* skills/create-flyway-migration/skill.md

## Output Location

Consumer:

```text
src/main/java/{basePackage}/{module}/integration/kafka/consumer/{EventName}Consumer.java
```

Integration event:

```text
src/main/java/{basePackage}/{module}/integration/event/{EventName}.java
```

Consumer service contract:

```text
src/main/java/{basePackage}/{module}/service/{UseCaseName}Service.java
```

Consumer service implementation:

```text
src/main/java/{basePackage}/{module}/service/impl/{UseCaseName}ServiceImpl.java
```

Optional idempotency table migration:

```text
src/main/resources/db/migration/V{version}__create_processed_events_table.sql
```

## Consumer Philosophy

Kafka consumers translate integration events into module use cases.

Consumers should:

* Receive messages
* Validate event shape
* Establish tenant context when required
* Delegate to services
* Handle idempotency
* Log technical failures

Consumers should not:

* Contain business workflows
* Access repositories directly
* Return API DTOs
* Parse JWT tokens
* Check HTTP permissions

## Listener Rules

Use:

```java
@KafkaListener
```

Example:

```java
@Component
@RequiredArgsConstructor
@Slf4j
public class UserCreatedConsumer {

    private final UserCreatedHandlerService userCreatedHandlerService;

    @KafkaListener(
        topics = UsersKafkaTopics.USER_CREATED_V1,
        groupId = "${spring.kafka.consumer.group-id}"
    )
    public void consume(
            UserCreatedIntegrationEvent event) {

        userCreatedHandlerService.handle(event);
    }
}
```

## Topic Rules

Consume from stable topic constants.

Example:

```text
users.user-created.v1
```

Avoid hardcoding topic literals in multiple classes.

## Consumer Group Rules

Consumer group ids must be environment-driven.

Example:

```yaml
spring:
  kafka:
    consumer:
      group-id: ${KAFKA_CONSUMER_GROUP:agentic-springboot-skills}
```

Do not hardcode production group ids inside Java code.

## Event Payload Rules

Consumers must use integration event DTOs.

Example:

```java
public class UserCreatedIntegrationEvent {

    private UUID eventId;

    private Integer schemaVersion;

    private UUID tenantId;

    private UUID userId;

    private String email;

    private LocalDateTime occurredAt;
}
```

Do not consume JPA entities.

## Service Delegation Rules

Consumers must delegate to a service.

Example:

```java
public interface UserCreatedHandlerService {

    void handle(UserCreatedIntegrationEvent event);
}
```

Implementation:

```java
@Service
@RequiredArgsConstructor
@Transactional
public class UserCreatedHandlerServiceImpl
        implements UserCreatedHandlerService {
}
```

## Transaction Rules

Business handling belongs inside service transactions.

Use:

```java
@Transactional
```

on the service implementation or handler method.

Avoid placing transaction boundaries directly on the consumer unless project conventions require it.

## Idempotency Rules

Consumers must be idempotent when events can be redelivered.

Use event id:

```java
UUID eventId
```

Recommended processed event table:

```sql
create table processed_events (
    id uuid primary key,
    tenant_id uuid null,
    event_id uuid not null,
    event_type varchar(150) not null,
    processed_at timestamp not null,
    created_at timestamp not null,
    updated_at timestamp not null,
    deleted_at timestamp null,
    created_by uuid null,
    updated_by uuid null,
    deleted_by uuid null
);
```

Add explicit unique constraint:

```sql
alter table processed_events
add constraint uk_processed_events_event_id
unique (event_id);
```

## Multi-Tenant Rules

Tenant-aware events must contain:

```java
UUID tenantId
```

Consumers must preserve tenant context when delegating to services.

If a tenant context holder exists, set and clear it safely around processing.

Do not process tenant-owned events without tenant context.

## Security Rules

Kafka consumers are not HTTP controllers.

They must not use:

```java
@PreAuthorize
```

They must not parse JWT tokens.

They must not rely on role names.

Authorization should have happened before the event was produced.

Consumer services still validate tenant ownership and business invariants.

## Error Handling Rules

Errors must be observable.

Log:

* topic
* event id
* tenant id
* event type
* exception type

Never log:

* passwords
* tokens
* secrets
* full sensitive payloads

Use dead-letter topics when configured.

## Retry Rules

Retries must be intentional.

Use Spring Kafka retry and dead-letter configuration when available.

Classify errors:

```text
Transient
Permanent
Poison message
```

Permanent validation failures should not retry forever.

## Ordering Rules

Ordering is controlled by producer keys and topic partitions.

Consumers must not assume global ordering across all tenants or aggregates.

If ordering matters, document the key strategy:

```text
tenantId
aggregateId
```

## Configuration Rules

Use Spring Boot Kafka configuration.

Example:

```yaml
spring:
  kafka:
    bootstrap-servers: ${KAFKA_BOOTSTRAP_SERVERS:localhost:9092}
    consumer:
      group-id: ${KAFKA_CONSUMER_GROUP:agentic-springboot-skills}
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
```

Configuration values must be environment-driven.

## Example Input

```text
Create Kafka consumer for UserCreated event.
```

## Example Output

```text
UserCreatedIntegrationEvent.java
UsersKafkaTopics.java
UserCreatedConsumer.java
UserCreatedHandlerService.java
UserCreatedHandlerServiceImpl.java
Optional processed_events Flyway migration
```

## AI Agent Rules

Agents must:

* Generate thin consumers
* Delegate business logic to services
* Use integration event DTOs
* Include idempotency guidance
* Preserve tenant context
* Avoid repository access from consumers
* Avoid HTTP permission annotations
* Avoid JWT parsing
* Use topic constants
* Use environment-driven configuration
* Include retry and dead-letter guidance when needed
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated Kafka consumers must not:

* Contain business workflows
* Inject repositories directly
* Consume JPA entities
* Use `@PreAuthorize`
* Parse JWT tokens
* Depend on role names
* Ignore tenant context
* Ignore idempotency
* Log secrets
* Retry poison messages forever

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Consumer class exists
* Integration event DTO exists
* Topic constant exists
* Consumer group is environment-driven
* Consumer delegates to service
* Service has interface and implementation
* Service transaction boundary exists
* Idempotency is addressed
* Tenant context is addressed
* Entities are not consumed
* Repositories are not injected into consumer
* JWT parsing does not exist
* Sensitive data is not logged
* Retry and dead-letter strategy is considered
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

