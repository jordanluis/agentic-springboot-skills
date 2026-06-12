---
name: create-docker-support
description: Generate Docker and container support for Spring Boot applications following the jordanluis Enterprise Architecture.
---

# Skill: Create Docker Support

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready Docker support for Spring Boot applications following the jordanluis Enterprise Architecture.

The generated Docker setup must support:

* Local development
* PostgreSQL
* Flyway migrations
* Environment variables
* Modular monolith deployments
* Future microservice extraction

## Architecture References

Before generating Docker files, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Files

Generate:

```text
Dockerfile
docker-compose.yml
.dockerignore
```

Optional:

```text
docker-compose.dev.yml
docker-compose.test.yml
```

## Dockerfile Rules

Use a multi-stage Docker build.

Recommended base:

```text
eclipse-temurin:21-jdk
eclipse-temurin:21-jre
```

## Dockerfile Example

```dockerfile
FROM eclipse-temurin:21-jdk AS build

WORKDIR /app

COPY mvnw .
COPY .mvn .mvn
COPY pom.xml .

RUN ./mvnw dependency:go-offline

COPY src src

RUN ./mvnw clean package -DskipTests

FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
```

## Docker Compose Rules

Compose must include:

* application
* postgres

Optional:

* redis
* kafka
* zookeeper
* pgadmin

## Docker Compose Example

```yaml
services:
  app:
    build: .
    container_name: jordanluis-app
    ports:
      - "8080:8080"
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/jordanluis
      SPRING_DATASOURCE_USERNAME: jordanluis
      SPRING_DATASOURCE_PASSWORD: jordanluis
      SPRING_PROFILES_ACTIVE: docker
    depends_on:
      - postgres

  postgres:
    image: postgres:16
    container_name: jordanluis-postgres
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: jordanluis
      POSTGRES_USER: jordanluis
      POSTGRES_PASSWORD: jordanluis
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

## Environment Variable Rules

Never hardcode production secrets.

Allowed for local development:

```text
POSTGRES_USER
POSTGRES_PASSWORD
SPRING_DATASOURCE_URL
SPRING_PROFILES_ACTIVE
```

Production secrets must come from:

```text
environment variables
secret manager
orchestration platform
```

## Docker Ignore Rules

Generate:

```text
target
.git
.idea
.vscode
*.iml
*.log
.env
```

## Profile Rules

Use a Docker Spring profile:

```text
docker
```

Example:

```yaml
SPRING_PROFILES_ACTIVE: docker
```

## Database Rules

PostgreSQL is the default database.

Use:

```text
postgres:16
```

unless explicitly requested otherwise.

## Flyway Rules

Flyway migrations should run automatically during application startup when enabled.

Do not run migrations manually from Docker unless explicitly requested.

## Security Rules

Never commit:

```text
production passwords
JWT secrets
private keys
tokens
```

## Multi-Tenant Rules

Docker setup must support multi-tenant applications without tenant-specific hardcoding.

Tenants belong in data, not infrastructure.

## Microservice Extraction Rules

Docker setup should be easy to split into multiple services later.

Use clear service names.

Avoid coupling unrelated modules in Docker configuration.

## Health Check Rules

Recommended app health endpoint:

```text
/actuator/health
```

Optional healthcheck:

```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
  interval: 30s
  timeout: 10s
  retries: 3
```

## Example Input

```text
Create Docker support for Spring Boot with PostgreSQL.
```

## Example Output

```text
Dockerfile
docker-compose.yml
.dockerignore
```

## AI Agent Rules

Agents must:

* Generate multi-stage Dockerfile
* Use Java 21
* Use PostgreSQL 16
* Avoid production secrets
* Include .dockerignore
* Use docker profile
* Keep setup microservice-ready

## Quality Checklist

Before finishing verify:

* Dockerfile exists
* docker-compose.yml exists
* .dockerignore exists
* Multi-stage build exists
* Java 21 is used
* PostgreSQL is included
* Production secrets are not committed
* Docker profile exists
* App exposes port 8080
* Compose can run locally

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

