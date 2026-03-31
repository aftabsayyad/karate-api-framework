# 🚀 Karate API Automation Framework

> **Production-grade REST API test automation framework built with Karate DSL, Java, and Maven.**
> Demonstrates real-world QA engineering skills including full CRUD coverage, authentication flows,
> schema validation, data-driven testing, and CI/CD integration.

**Author:** Aftab Sayyad — QA Automation Engineer
**LinkedIn:** [linkedin.com/in/aftab-sayyad-9b1996b9](https://www.linkedin.com/in/aftab-sayyad-9b1996b9/)

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Tech Stack](#-tech-stack)
- [Framework Architecture](#-framework-architecture)
- [Test Coverage](#-test-coverage)
- [Setup & Installation](#-setup--installation)
- [Running Tests](#-running-tests)
- [Test Reporting](#-test-reporting)
- [CI/CD Integration](#-cicd-integration)
- [Sample Scenarios](#-sample-scenarios)
- [Why This Project Matters](#-why-this-project-matters)

---

## 🎯 Project Overview

This framework automates REST API testing against two public APIs:

| API | Base URL | Used For |
|-----|----------|----------|
| **ReqRes** | `https://reqres.in/api` | Users CRUD, Auth, Negative tests |
| **JSONPlaceholder** | `https://jsonplaceholder.typicode.com` | Posts CRUD, Schema validation |

### What It Tests
- ✅ Full CRUD operations (GET, POST, PUT, PATCH, DELETE)
- ✅ Token-based authentication (login → extract token → use in headers)
- ✅ JSON schema validation on every response
- ✅ Positive scenarios — happy path coverage
- ✅ Negative scenarios — 400/404 errors, missing fields, invalid data
- ✅ Edge cases — empty payloads, large inputs, special characters, boundary values
- ✅ Data-driven testing — from external JSON and CSV/Scenario Outline sources
- ✅ End-to-end chained flows (Login → Token → Authenticated Request)

---

## 🛠 Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| **Karate DSL** | 1.4.0 | API test automation framework |
| **Java** | 11 | Runtime language |
| **Maven** | 3.9+ | Build and dependency management |
| **JUnit 5** | 5.10.0 | Test runner integration |
| **Cucumber** | Built-in | BDD-style feature files + HTML reporting |
| **Jenkins** | 2.x | CI/CD pipeline execution |
| **GitHub Actions** | — | Cloud CI/CD integration |

---

## 🏗 Framework Architecture

```
karate-api-framework/
│
├── 📁 src/test/
│   ├── 📁 java/
│   │   └── runner/
│   │       └── ParallelRunner.java          # JUnit5 parallel test runner
│   │
│   └── 📁 resources/
│       ├── karate-config.js                 # Global env config & settings
│       │
│       ├── 📁 features/                     # All BDD feature files
│       │   ├── users/
│       │   │   ├── users-crud.feature       # Full CRUD — positive tests
│       │   │   ├── users-negative.feature   # Negative & edge cases
│       │   │   └── data-driven.feature      # CSV + JSON data-driven tests
│       │   ├── posts/
│       │   │   └── posts.feature            # Posts CRUD via JSONPlaceholder
│       │   └── auth/
│       │       └── auth.feature             # Login, token flow, auth failures
│       │
│       ├── 📁 schemas/                      # JSON schema definitions
│       │   ├── user-schema.json             # Single user object schema
│       │   ├── user-list-schema.json        # Paginated list response schema
│       │   └── post-schema.json             # Post object schema
│       │
│       ├── 📁 data/                         # External test data
│       │   ├── users-data.json              # User records for batch ops
│       │   └── user-ids.json               # User IDs for batch GETs
│       │
│       └── 📁 utils/                        # Reusable utility features
│           ├── get-user.feature             # Reusable GET user call
│           └── update-user.feature          # Reusable PUT user call
│
├── 📁 .github/workflows/
│   └── karate-tests.yml                     # GitHub Actions CI pipeline
│
├── Jenkinsfile                              # Jenkins declarative pipeline
├── pom.xml                                  # Maven configuration
└── README.md                                # This file
```

---

## 📊 Test Coverage

| Feature File | Scenarios | Tags | API |
|---|---|---|---|
| `users-crud.feature` | 8 | @smoke @get @post @put @delete @e2e | ReqRes |
| `users-negative.feature` | 11 | @negative @edge @auth | ReqRes |
| `data-driven.feature` | 4 | @csv @json @data-driven | ReqRes |
| `posts.feature` | 8 | @smoke @get @post @put @delete | JSONPlaceholder |
| `auth.feature` | 8 | @smoke @auth @negative @e2e | ReqRes |
| **Total** | **~40** | | |

### Tag Strategy

| Tag | Purpose |
|-----|---------|
| `@smoke` | Critical path — fast feedback (run on every commit) |
| `@regression` | Full suite (run nightly) |
| `@negative` | Error handling and failure scenarios |
| `@edge` | Boundary and edge case testing |
| `@auth` | Authentication and token flows |
| `@data-driven` | Parameterized / external data tests |
| `@e2e` | End-to-end chained API flows |

---

## ⚙ Setup & Installation

### Prerequisites

```bash
# Verify Java 11+
java -version

# Verify Maven 3.9+
mvn -version
```

### Clone & Install

```bash
# 1. Clone the repository
git clone https://github.com/aftab-sayyad/karate-api-framework.git
cd karate-api-framework

# 2. Resolve dependencies
mvn dependency:resolve

# 3. Validate project structure
mvn validate
```

---

## ▶ Running Tests

### Run All Tests (default: dev environment)
```bash
mvn test
```

### Run by Environment
```bash
mvn test -Denv=dev
mvn test -Denv=qa
mvn test -Denv=prod
```

### Run by Tags
```bash
# Smoke tests only (fast feedback)
mvn test -Dkarate.options="--tags @smoke"

# Regression suite
mvn test -Dkarate.options="--tags @regression"

# Negative tests only
mvn test -Dkarate.options="--tags @negative"

# Auth tests only
mvn test -Dkarate.options="--tags @auth"

# Exclude edge cases
mvn test -Dkarate.options="--tags ~@edge"
```

### Run with Parallel Threads
```bash
# 4 parallel threads (default)
mvn test -DforkCount=4

# Single thread (sequential)
mvn test -DforkCount=1
```

### Run Specific Feature File
```bash
mvn test -Dkarate.options="classpath:features/users/users-crud.feature"
```

---

## 📈 Test Reporting

After every test run, reports are generated at:

```
target/
├── karate-reports/
│   ├── karate-summary.html    ← Main Cucumber HTML report
│   ├── karate-timeline.html   ← Execution timeline
│   └── features/              ← Per-feature detailed reports
└── surefire-reports/
    └── *.xml                  ← JUnit XML (for Jenkins)
```

Open the report:
```bash
# macOS
open target/karate-reports/karate-summary.html

# Linux
xdg-open target/karate-reports/karate-summary.html

# Windows
start target/karate-reports/karate-summary.html
```

---

## 🔄 CI/CD Integration

### Jenkins Pipeline

The `Jenkinsfile` provides a declarative pipeline with:

1. **Checkout** — Pull latest code
2. **Validate** — Verify Maven project integrity
3. **Smoke Tests** — Fast feedback gate (blocks regression if smoke fails)
4. **Full Regression** — Complete test suite execution
5. **Publish Reports** — Cucumber HTML + JUnit XML artifacts
6. **Notify** — Pass/fail status (email/Slack configurable)

```
Jenkins → New Pipeline → Pipeline from SCM → Point to this repo
```

### GitHub Actions

Trigger events:
- **Push** to `main` or `develop`
- **Pull Request** to `main`
- **Scheduled** nightly at 02:00 UTC
- **Manual dispatch** with environment + tag selection

---

## 📝 Sample Scenarios

### 1. Full CRUD Flow
```gherkin
Scenario: POST /users — Create a new user successfully
  Given path '/users'
  And   request { "name": "Aftab Sayyad", "job": "QA Engineer" }
  When  method POST
  Then  status 201
  And   match response.name == 'Aftab Sayyad'
  And   match response.id   == '#string'
```

### 2. Token Authentication Flow
```gherkin
Scenario: E2E — Login, extract token, use for authenticated GET
  Given path '/login'
  And   request { "email": "eve.holt@reqres.in", "password": "cityslicka" }
  When  method POST
  Then  status 200
  * def token = 'Bearer ' + response.token

  Given path '/users/2'
  And   header Authorization = token
  When  method GET
  Then  status 200
  And   match response.data.id == 2
```

### 3. Schema Validation
```gherkin
Scenario: Validate all users in list match schema
  * def schema = read('classpath:schemas/user-schema.json')
  Given path '/users'
  When  method GET
  Then  status 200
  And   match each response.data == schema
```

### 4. Data-Driven Testing
```gherkin
Scenario Outline: Create user from external data: <name>
  Given path '/users'
  And   request { "name": "<name>", "job": "<job>" }
  When  method POST
  Then  status 201

  Examples:
    | name           | job              |
    | Aftab Sayyad   | QA Engineer      |
    | Priya Sharma   | Test Lead        |
    | Rahul Mehta    | API Specialist   |
```

### 5. Negative Testing
```gherkin
Scenario: POST /login — Missing password returns 400
  Given path '/login'
  And   request { "email": "eve.holt@reqres.in" }
  When  method POST
  Then  status 400
  And   match response.error == 'Missing password'
```

---

## 💼 Why This Project Matters

This framework demonstrates the exact skills recruiters look for in a **Senior QA Automation Engineer**:

| Skill | Demonstrated By |
|-------|----------------|
| **API Automation** | 40+ scenarios across CRUD, Auth, Posts |
| **Framework Design** | Modular features, reusable utils, config-driven setup |
| **BDD/Gherkin** | Business-readable scenarios aligned to requirements |
| **Data-Driven Testing** | JSON + CSV-driven parameterized execution |
| **Schema Validation** | Strict JSON schema assertions on every response |
| **Negative Testing** | 15+ error, boundary, and edge case scenarios |
| **Authentication** | Real token extraction and header injection |
| **CI/CD** | Jenkins pipeline + GitHub Actions YAML |
| **Parallel Execution** | 4-thread parallel run via Maven Surefire |
| **Reporting** | Cucumber HTML + JUnit XML for stakeholders |
| **Environment Config** | dev/qa/prod switching via single CLI param |
| **AI-Augmented Approach** | Framework designed using Cursor AI + Karate |

---

## 📬 Contact

**Aftab Sayyad** — QA Automation Engineer

- 📧 Email: [aftabsayyad1988@gmail.com](mailto:aftabsayyad1988@gmail.com)
- 🔗 LinkedIn: [linkedin.com/in/aftab-sayyad-9b1996b9](https://www.linkedin.com/in/aftab-sayyad-9b1996b9/)
- 🐙 GitHub: [github.com/aftab-sayyad](https://github.com/aftab-sayyad)

---

*Built with ❤️ by Aftab Sayyad — Proving that quality is not an accident, it's a habit.*
