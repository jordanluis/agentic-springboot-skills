# agentic-springboot-skills

![jordanluis Enterprise Architecture](https://img.shields.io/badge/jordanluis-Enterprise_Architecture-orange?style=for-the-badge)


Enterprise Spring Boot architecture patterns, development standards, and reusable AI coding skills for building production-ready applications.

![Java](https://img.shields.io/badge/Java-21-orange)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-3+-green)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue)
![Flyway](https://img.shields.io/badge/Flyway-Supported-red)
![AI Agents](https://img.shields.io/badge/AI_Agents-Codex%20%7C%20Claude%20%7C%20Antigravity-purple)

 
## Overview

This repository contains the architecture guidelines, development standards, and AI coding skills I use when designing enterprise Spring Boot applications.

The goal is to provide a reusable architecture that can be consumed by:

- OpenAI Codex
- Claude Code
- Antigravity
- GPT
- Other AI Coding Agents

The examples use the `com.jordanluis` package structure.

## AI Agent Support

Currently supported:

- Codex
- Claude Code
- Antigravity

## Installation

```bash
./install.sh --help
./install.sh -t codex -d /path/to/project
./install.sh -t claude -d /path/to/project
./install.sh -t antigravity -d /path/to/project
```

## Why?

Most AI-generated Spring Boot projects suffer from:

- Missing architecture
- Security inconsistencies
- Entity leakage through APIs
- Weak module boundaries
- Tight coupling
- Missing multi-tenancy
- Poor testing
- No migration strategy

This repository provides reusable enterprise-grade skills that allow AI coding agents to generate consistent, secure, modular, and production-ready Spring Boot applications.

## Architecture Principles

- Modular Monolith First
- Microservice Ready
- DTO Driven APIs
- UUID Based Domain Model
- Multi-Tenant by Default
- Permission-Based Security
- Dynamic Roles
- AOP for Cross-Cutting Concerns
- Flyway Database Migrations
- PostgreSQL
- Java 21
- Spring Boot 3+
- Agent-Friendly Development

## Current Status

```text
Architecture Documents : 4
Skills                 : 40+
Supported Agents       : 3
Java Version           : 21
Spring Boot Version    : 3+
Database               : PostgreSQL
Migration Tool         : Flyway
```

## Included Architecture Documentation

```text
architecture/
├── ARCHITECTURE.md
├── AUDITING.md
├── MODULES.md
└── SECURITY.md
```

## Skills

### Core Skills

```text
create-module
create-entity
create-dto
create-repository
create-service
create-controller
create-mapper
create-crud
```

### Security Skills

```text
create-security-module
create-permission
create-role-management
create-current-user-provider
create-current-tenant-provider
create-tenant-context
```

### Architecture Skills

```text
create-domain-event
create-kafka-producer
create-kafka-consumer
create-outbox-pattern
create-correlation-id
create-module-extraction-plan
create-architecture-decision-record
```

### API Skills

```text
create-api-response
create-openapi
create-search-endpoint
create-pagination
create-filter-specification
create-validation
```

### Infrastructure Skills

```text
create-flyway-migration
create-docker-support
create-github-actions
create-aop-logging
create-aop-auditing
create-audit-log
```

### Testing Skills

```text
create-unit-test
create-integration-test
create-test-data-builder
```

### Documentation & Review Skills

```text
create-module-readme
review-architecture
```

For the complete catalog, see:

```text
docs/SKILLS.md
```

## Repository Structure

```text
agentic-springboot-skills
│
├── architecture/
├── skills/
├── .codex/
│   └── skills/
├── docs/
│   └── SKILLS.md
├── AGENTS.md
├── install.sh
└── README.md
```

## Vision

The long-term goal is to build a reusable enterprise architecture platform where AI coding agents can generate consistent, secure, modular, and production-ready Spring Boot applications using the same architectural standards.

---

Part of the **jordanluis Enterprise Architecture**.

Author: jordanluis (Luis Alejandro Jordan Perez)

🌐 GitHub: jordanluis | 💼 LinkedIn: jordanluis-bolivia | 📧 jordanluis@gmail.com
