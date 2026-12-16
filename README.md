# SentinelScan

**A Hybrid Application Security Assessment Platform**

SentinelScan is a security assessment platform designed to help developers identify, understand, and manage security vulnerabilities in their applications.

It combines Static Application Security Testing (SAST), Software Composition Analysis (SCA), and Dynamic Application Security Testing (DAST) into a unified platform with centralized findings and AI-assisted explanations.

> Status: Under Development

## Problem Statement

Application security testing often requires developers to use multiple independent tools for source-code analysis, dependency scanning, and web application security testing.

The results are scattered across different reports and formats, making it difficult to understand, prioritize, and manage security issues.

SentinelScan aims to simplify this process by integrating multiple security scanning techniques into one platform.

## Key Objectives

- Identify potential vulnerabilities in application source code.
- Detect exposed secrets and sensitive credentials.
- Identify vulnerable third-party dependencies.
- Assess web application security using dynamic testing.
- Normalize and correlate findings from multiple scanners.
- Provide understandable vulnerability explanations and remediation guidance.
- Generate centralized security assessment reports.

## Planned Features

### 1. Source Code Security Analysis (SAST)

- Java and JavaScript/TypeScript support.
- Static code analysis using Semgrep.
- Custom security detection rules.
- Identification of common injection vulnerabilities and insecure coding practices.

### 2. Secret Detection

- Hardcoded passwords, API keys, tokens, and private keys.
- Secret detection using Gitleaks and custom rules.

### 3. Software Composition Analysis (SCA)

- Identify vulnerable third-party dependencies.
- Detect known vulnerabilities using dependency analysis tools.
- Map findings to relevant CVEs and severity information.

### 4. Dynamic Application Security Testing (DAST)

- URL-based web application assessment.
- Passive security analysis using OWASP ZAP Baseline.
- Detection of selected web security misconfigurations.

### 5. Unified Vulnerability Management

- Centralized findings from different scanners.
- Finding classification and deduplication.
- Severity and confidence assessment.
- CWE and OWASP category mapping.

### 6. AI-Assisted Security Insights

- Explain identified vulnerabilities in understandable language.
- Provide remediation suggestions.
- Generate human-readable security reports.

## Supported Assessment Targets

- Source code uploaded as ZIP archives.
- GitHub repositories.
- Cloud-hosted web applications.
- Locally running web applications through a lightweight local scanning agent.

## Technology Stack

| Component           | Technology                   |
| ------------------- | ---------------------------- |
| Frontend            | React, TypeScript            |
| Backend             | Node.js, Express, TypeScript |
| Database            | PostgreSQL                   |
| ORM                 | Prisma                       |
| Job Queue           | Redis, BullMQ                |
| Containerization    | Docker                       |
| Static Analysis     | Semgrep                      |
| Secret Detection    | Gitleaks                     |
| Dependency Analysis | OWASP Dependency-Check       |
| Dynamic Testing     | OWASP ZAP Baseline           |

## Project Architecture

SentinelScan follows a modular monolith architecture with separate scanning worker processes.

The platform consists of:

- Frontend application
- Backend API and assessment orchestration
- Source-code scanning worker
- Cloud-based DAST worker
- Lightweight local scanning agent
- Shared vulnerability finding and reporting system

## Project Structure

```text
SentinelScan/
├── apps/
│   ├── backend/
│   ├── frontend/
│   ├── local-agent/
│   └── source-worker/
├── docs/
├── infrastructure/
│   ├── database/
│   └── docker/
├── packages/
│   ├── config/
│   ├── scanner-contracts/
│   └── shared/
├── .gitignore
├── package.json
└── README.md
```

## Development Roadmap

- [ ] Project foundation and monorepo configuration
- [ ] Backend API and database integration
- [ ] User authentication and project management
- [ ] Source-code scanning integration
- [ ] Secret detection and dependency analysis
- [ ] Unified vulnerability finding management
- [ ] Web application scanning with OWASP ZAP
- [ ] Local scanning agent
- [ ] AI-assisted explanations and reporting
- [ ] Testing and evaluation

## Project Status

SentinelScan is currently under active development. Features and architecture may evolve as implementation progresses.

---

**Built as a software engineering project focused on application security automation.**
