---
name: create-aop-logging
description: Generate centralized Spring AOP logging infrastructure with execution timing, exception logging, correlation ID awareness, and sensitive-data protection following the jordanluis Enterprise Architecture.
---

# Skill: Create AOP Logging

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate centralized logging infrastructure using Spring AOP.

Logging is a cross-cutting concern and must be implemented outside business logic.

Controllers and services should not contain repetitive logging statements.

## Architecture References

Before generating code, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
src/main/java/{basePackage}/common/aop
```

## Required Components

Generate:

```text
LoggingAspect
```

Optional:

```text
LogExecutionTime
```

## Logging Philosophy

Logging should be:

* Consistent
* Centralized
* Structured
* Correlation-aware
* Easy to disable
* Easy to extend

Logging should never pollute business logic.

Bad:

```java
log.info("Entering create user");
```

inside every service method.

Good:

```text
AOP logs entry, exit, duration and failures.
```

## Aspect Rules

Use:

```java
@Aspect
@Component
@Slf4j
```

Example:

```java
@Aspect
@Component
@Slf4j
public class LoggingAspect {
}
```

## Pointcut Rules

Default targets:

```text
controller package
service package
```

Examples:

```java
execution(* ..controller..*(..))
```

```java
execution(* ..service..*(..))
```

## Controller Logging

Log:

* HTTP operation
* Controller name
* Method name
* Correlation ID
* Duration

Example:

```text
[REQUEST]
UserController.create
correlationId=...
```

## Service Logging

Log:

* Service name
* Method name
* Execution time

Example:

```text
[SERVICE]
UserService.create
duration=15ms
```

## Exception Logging

Log:

* Exception type
* Message
* Correlation ID

Example:

```text
[ERROR]
UserService.create
ResourceNotFoundException
```

## Around Advice

Preferred advice:

```java
@Around(...)
```

Example:

```java
@Around(
    "controllerMethods() || serviceMethods()"
)
public Object logExecution(
        ProceedingJoinPoint joinPoint)
        throws Throwable {

    long start = System.currentTimeMillis();

    try {

        Object result =
            joinPoint.proceed();

        long duration =
            System.currentTimeMillis() - start;

        log.info(
            "{}.{} completed in {} ms",
            joinPoint.getSignature()
                .getDeclaringTypeName(),
            joinPoint.getSignature()
                .getName(),
            duration
        );

        return result;

    } catch (Exception ex) {

        log.error(
            "{}.{} failed",
            joinPoint.getSignature()
                .getDeclaringTypeName(),
            joinPoint.getSignature()
                .getName(),
            ex
        );

        throw ex;
    }
}
```

## Correlation ID Rules

If correlation IDs exist:

```text
X-Correlation-ID
```

include them in log messages.

Example:

```text
correlationId=123456
```

## Sensitive Data Rules

Never log:

```text
password
passwordHash
jwt
token
secret
apiKey
creditCard
```

Logging aspects must sanitize data when needed.

## Request Body Rules

Avoid logging full request bodies by default.

Only log:

```text
controller
method
duration
correlationId
```

unless explicitly requested.

## Multi-Tenant Rules

When available include:

```text
tenantId
userId
```

in log context.

Example:

```text
tenantId=...
userId=...
```

## Execution Time Annotation

Optional custom annotation:

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface LogExecutionTime {
}
```

## Metrics Rules

Recommended metrics:

```text
executionTime
errorCount
successCount
```

Future integration:

```text
Micrometer
Prometheus
Grafana
```

## Package Structure

Example:

```text
common
└── aop
    ├── LoggingAspect.java
    └── LogExecutionTime.java
```

## Example Input

```text
Create centralized logging using AOP.
```

## Example Output

```text
LoggingAspect
```

with:

```text
controller logging
service logging
execution time logging
exception logging
correlation id support
```

## Quality Checklist

Before finishing verify:

* @Aspect exists
* @Component exists
* Logging is centralized
* Controllers contain no repetitive logs
* Services contain no repetitive logs
* Execution time is measured
* Exceptions are logged
* Sensitive data is not logged
* Correlation IDs are supported
* Multi-tenant context is supported
* Code compiles with Spring Boot 3+

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

