---
name: create-correlation-id
description: Generate correlation ID infrastructure for HTTP filters, response headers, logs, error responses, audit logs, Kafka propagation, and external calls following the jordanluis Enterprise Architecture.
---

# Skill: Create Correlation ID

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready correlation ID infrastructure following the jordanluis Enterprise Architecture.

Correlation IDs connect request logs, service logs, error responses, audit logs, Kafka events, and external integrations.

Correlation ID support is a cross-cutting concern and must be centralized.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

Related skills:

* skills/create-aop-logging/skill.md
* skills/create-global-exception-handler/skill.md
* skills/create-api-response/skill.md
* skills/create-audit-log/skill.md
* skills/create-kafka-producer/skill.md
* skills/create-kafka-consumer/skill.md

## Output Location

Correlation package:

```text
src/main/java/{basePackage}/common/correlation
```

Context:

```text
src/main/java/{basePackage}/common/correlation/CorrelationIdContext.java
```

Provider:

```text
src/main/java/{basePackage}/common/correlation/CorrelationIdProvider.java
```

Filter:

```text
src/main/java/{basePackage}/common/correlation/CorrelationIdFilter.java
```

Optional constants:

```text
src/main/java/{basePackage}/common/correlation/CorrelationHeaders.java
```

Optional Kafka support:

```text
src/main/java/{basePackage}/common/correlation/CorrelationKafkaHeaders.java
```

## Correlation Philosophy

Every request should have a correlation ID.

If the client sends one, preserve it.

If the client does not send one, generate it.

Propagate it through:

* Logs
* Error responses
* API responses
* Audit logs
* Kafka headers
* External HTTP calls

## Header Rules

Use:

```text
X-Correlation-ID
```

as the default HTTP header.

Generate constants.

Example:

```java
public final class CorrelationHeaders {

    public static final String CORRELATION_ID =
        "X-Correlation-ID";

    private CorrelationHeaders() {
    }
}
```

## Context Rules

Use a context holder for infrastructure.

Example:

```java
public final class CorrelationIdContext {

    private static final ThreadLocal<String> CURRENT =
        new ThreadLocal<>();

    private CorrelationIdContext() {
    }

    public static void set(
            String correlationId) {

        CURRENT.set(correlationId);
    }

    public static String get() {

        return CURRENT.get();
    }

    public static void clear() {

        CURRENT.remove();
    }
}
```

Always clear context.

## Provider Rules

Generate:

```java
public interface CorrelationIdProvider {

    String getCorrelationId();
}
```

Implementation should read from:

```text
CorrelationIdContext
```

and generate a value if missing when appropriate.

## Filter Rules

Use:

```java
OncePerRequestFilter
```

Filter must:

* Read `X-Correlation-ID`
* Generate ID when missing
* Set context
* Add response header
* Clear context in finally

Example:

```java
try {
    CorrelationIdContext.set(correlationId);
    response.setHeader(
        CorrelationHeaders.CORRELATION_ID,
        correlationId
    );
    filterChain.doFilter(
        request,
        response
    );
}
finally {
    CorrelationIdContext.clear();
}
```

## ID Generation Rules

Use:

```java
UUID.randomUUID().toString()
```

unless project standards require ULID or another format.

Do not include sensitive information in correlation IDs.

## Logging Rules

Logs should include:

```text
correlationId
```

When using MDC:

```java
MDC.put("correlationId", correlationId);
```

Always remove MDC values in:

```java
finally
```

Do not log full request bodies by default.

## Error Response Rules

GlobalExceptionHandler should include:

```java
correlationId
```

in:

```java
ErrorResponse
```

This helps clients report errors.

## API Response Rules

ApiResponse may include:

```java
correlationId
```

Use ResponseFactory when repeated response building becomes noisy.

## Audit Log Rules

Audit logs should include:

```java
correlationId
```

when available.

This links audit records to request and service logs.

## Kafka Producer Rules

Kafka producers should include correlation ID in headers when available.

Header:

```text
X-Correlation-ID
```

or Kafka-specific constant.

Do not place correlation ID only in logs when events cross service boundaries.

## Kafka Consumer Rules

Kafka consumers should read correlation ID from headers and set context during message processing.

Always clear context after processing.

If no correlation ID exists, generate one for processing logs.

## External Client Rules

When generating HTTP clients, propagate:

```text
X-Correlation-ID
```

to downstream services.

Do not create new correlation IDs for downstream calls inside the same request unless explicitly required.

## Multi-Tenant Rules

Correlation ID is not a tenant identifier.

Do not encode tenant data inside correlation IDs.

Logs may include both:

```text
tenantId
correlationId
```

as separate fields.

## Security Rules

Correlation IDs must not contain:

* JWT tokens
* user email
* tenant code
* secrets
* personal data

Treat incoming correlation ID as untrusted input.

Validate length.

Recommended max:

```text
120
```

## Testing Rules

Generate tests for:

* Existing header is preserved
* Missing header generates ID
* Response header is set
* Context is available during request
* Context is cleared after request
* Error response includes correlation ID
* Kafka headers propagate when applicable

## Example Input

```text
Create correlation ID infrastructure.
```

## Example Output

```text
CorrelationHeaders
CorrelationIdContext
CorrelationIdProvider
CorrelationIdFilter
Kafka correlation propagation helpers
Tests
```

## AI Agent Rules

Agents must:

* Use `X-Correlation-ID`
* Generate ID when missing
* Preserve client ID when present
* Add response header
* Clear context in finally
* Include correlation ID in errors
* Include correlation ID in logs
* Propagate through Kafka when needed
* Propagate through external HTTP clients when needed
* Avoid sensitive data
* Use Java 21 and Spring Boot 3+ conventions

## Restrictions

Generated correlation ID support must not:

* Leak context across requests
* Store sensitive data
* Encode tenant data
* Encode user data
* Trust unbounded incoming header values
* Omit response header
* Forget MDC cleanup
* Generate duplicate competing correlation systems

## Quality Checklist

Before finishing verify:

* Full target path is correct
* Header constant exists
* Context exists
* Provider exists
* Filter exists
* Missing ID is generated
* Incoming ID is preserved
* Response header is set
* Context is cleared
* MDC is cleared when used
* ErrorResponse includes correlation ID
* Audit logs can include correlation ID
* Kafka propagation is considered
* Sensitive data is excluded
* Tests cover lifecycle behavior
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

