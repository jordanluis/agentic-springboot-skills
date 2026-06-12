---
name: create-github-actions
description: Generate GitHub Actions CI/CD workflows for Spring Boot projects following the jordanluis Enterprise Architecture.
---

# Skill: Create GitHub Actions

Part of the jordanluis Enterprise Architecture.

Author: jordanluis (Luis Alejandro Jordan Perez)

## Purpose

Generate production-ready GitHub Actions workflows for Spring Boot applications following the jordanluis Enterprise Architecture.

The workflow must validate code automatically before merge or deployment.

## Architecture References

Before generating CI/CD files, the agent must follow:

* architecture/ARCHITECTURE.md
* architecture/MODULES.md
* architecture/SECURITY.md
* architecture/AUDITING.md

## Output Location

Generate:

```text
.github/workflows/ci.yml
```

Optional:

```text
.github/workflows/release.yml
.github/workflows/docker.yml
```

## CI Philosophy

Every pull request should validate:

* Compilation
* Unit tests
* Integration tests
* Static checks
* Package build

Broken code should not reach the main branch.

## Required Workflow

Generate:

```text
ci.yml
```

## Java Version

Use:

```text
Java 21
```

## Build Tool Rules

Detect build tool:

```text
Maven
Gradle
```

Default:

```text
Maven
```

## Maven Workflow Example

```yaml
name: CI

on:
  push:
    branches:
      - main
  pull_request:
    branches:
      - main

jobs:
  build:
    name: Build and Test
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_DB: jordanluis_test
          POSTGRES_USER: jordanluis
          POSTGRES_PASSWORD: jordanluis
        ports:
          - 5432:5432
        options: >-
          --health-cmd="pg_isready -U jordanluis -d jordanluis_test"
          --health-interval=10s
          --health-timeout=5s
          --health-retries=5

    env:
      SPRING_DATASOURCE_URL: jdbc:postgresql://localhost:5432/jordanluis_test
      SPRING_DATASOURCE_USERNAME: jordanluis
      SPRING_DATASOURCE_PASSWORD: jordanluis
      SPRING_PROFILES_ACTIVE: test

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Java
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 21
          cache: maven

      - name: Make Maven wrapper executable
        run: chmod +x mvnw

      - name: Build
        run: ./mvnw clean verify
```

## Gradle Workflow Example

```yaml
name: CI

on:
  push:
    branches:
      - main
  pull_request:
    branches:
      - main

jobs:
  build:
    name: Build and Test
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Java
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 21
          cache: gradle

      - name: Make Gradle wrapper executable
        run: chmod +x gradlew

      - name: Build
        run: ./gradlew clean build
```

## Test Rules

CI must run:

```text
unit tests
integration tests
```

For Maven:

```bash
./mvnw clean verify
```

For Gradle:

```bash
./gradlew clean build
```

## PostgreSQL Rules

If integration tests require database access, include PostgreSQL service.

Default:

```text
postgres:16
```

## Secret Rules

Never hardcode production secrets.

Allowed local CI values:

```text
jordanluis
jordanluis_test
```

Production secrets must use:

```text
GitHub Secrets
```

Example:

```yaml
${{ secrets.DOCKER_USERNAME }}
```

## Docker Build Rules

If Docker support exists, optionally generate Docker validation.

Example:

```yaml
- name: Build Docker image
  run: docker build -t jordanluis-app .
```

## Branch Rules

Default branches:

```text
main
```

Workflow should run on:

```text
push
pull_request
```

## Cache Rules

Use dependency caching.

Maven:

```yaml
cache: maven
```

Gradle:

```yaml
cache: gradle
```

## Security Rules

CI must not print:

```text
JWT secrets
passwords
tokens
private keys
```

## Example Input

```text
Create GitHub Actions CI for Spring Boot Maven project.
```

## Example Output

```text
.github/workflows/ci.yml
```

## AI Agent Rules

Agents must:

* Use Java 21
* Detect Maven or Gradle
* Run tests
* Use dependency cache
* Add PostgreSQL when needed
* Avoid production secrets
* Keep workflow simple and reliable

## Quality Checklist

Before finishing verify:

* ci.yml exists
* Java 21 is configured
* Checkout step exists
* Build step exists
* Tests run
* Dependency cache exists
* PostgreSQL exists when needed
* No production secrets are hardcoded
* Workflow runs on push
* Workflow runs on pull request

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 [jordanluis@gmail.com](mailto:jordanluis@gmail.com)

