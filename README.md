# DisputeIntake

Internal banking case management tool. Customers dispute transactions
they own, and operations staff manage cases through RAISED,
UNDER_REVIEW and RESOLVED.

A portfolio and learning project using Spring Boot 3, Java 21,
PostgreSQL, Kafka, S3 and React with TypeScript.

## Current implementation status

The repository currently contains service scaffolds, frontend
placeholders and local development infrastructure. Business APIs,
authentication, event processing and AWS deployment are planned
features, not completed functionality.

## Planned features

- Raise disputes against transactions owned by the caller.
- Structured reason codes, notes and optional evidence uploads.
- One open dispute per transaction, enforced by the database.
- OPS-only status transitions with history and resolution outcomes.
- Transactional outbox and idempotent notification processing.

## Architecture

| Component | Port | Responsibility | Storage |
|---|---:|---|---|
| transaction-service | 8081 | Transactions and ownership | transactions schema |
| dispute-service | 8082 | Disputes, evidence, history and outbox | disputes schema, S3 |
| notification-service | 8083 | Event consumption and mock notifications | notifications schema |
| frontend | 5173 | Customer and operations views | N/A |

Kafka topics: `dispute-events` and `dispute-events.DLT`.

See [Architecture](docs/ARCHITECTURE.md).

## Repository layout

```text
dispute-intake/
  backend/
    pom.xml
    transaction-service/
    dispute-service/
    notification-service/
  frontend/
  docs/
    ARCHITECTURE.md
    adr/
  scripts/
  infra/
    docker/
    aws/
  docker-compose.yml
  .env.example
  Jenkinsfile
  mvnw
  mvnw.cmd
```

## Prerequisites

- Java 21
- Maven 3.9+ or the included Maven Wrapper
- Node.js 22.12+ and npm
- Docker and Docker Compose with wait support
- Bash and OpenSSL (Git Bash on Windows)
- AWS CLI for future deployment only

Ensure ports 5432, 9092, 4566, 8081-8083 and 5173
are available.

## Quick start

Clone the repository and check out the appropriate development
branch. The initialization changes must be merged or present
in the selected branch.

Run the following commands from the repository root using Bash:

```bash
git clone https://github.com/Eva-Packaging/dispute-intake.git
cd dispute-intake
cp .env.example .env
bash scripts/dev-up.sh
./mvnw -f backend/pom.xml clean verify
```

On Windows PowerShell, use:

```powershell
Copy-Item .env.example .env
$env:MSYS_NO_PATHCONV = "1"
& "C:\Program Files\Git\bin\bash.exe" scripts/dev-up.sh
.\mvnw.cmd -f backend/pom.xml clean verify
```

Do not overwrite an existing customized .env file.

Start each service in a separate terminal from the repository root:

```bash
java -jar backend/transaction-service/target/transaction-service-0.0.1-SNAPSHOT.jar
```

```bash
java -jar backend/dispute-service/target/dispute-service-0.0.1-SNAPSHOT.jar
```

```bash
java -jar backend/notification-service/target/notification-service-0.0.1-SNAPSHOT.jar
```

Start the frontend in another terminal:

```bash
cd frontend
npm ci
npm run dev
```

Open http://localhost:5173.

Verify service health:

- http://localhost:8081/actuator/health
- http://localhost:8082/actuator/health
- http://localhost:8083/actuator/health

Each health endpoint should return UP.

## Local infrastructure

| Dependency | Address |
|---|---|
| PostgreSQL 16 | localhost:5432 |
| Kafka | localhost:9092 |
| LocalStack S3 | localhost:4566 |

PostgreSQL initializes separate schemas and logins for the
three services. Kafka topics and the evidence bucket are
created during local startup.

If a port is occupied, identify the conflicting container
using `docker ps` before stopping or changing anything.

## Development JWTs

```bash
bash scripts/dev-token.sh CUSTOMER
bash scripts/dev-token.sh OPS
```

These are development-only tokens. Authentication integration
and final JWT claim compatibility remain pending.

## Planned API

| Method | Path | Role |
|---|---|---|
| POST | /disputes | CUSTOMER |
| GET | /disputes/mine | CUSTOMER |
| GET | /disputes/{id} | Owner or OPS |
| POST | /disputes/{id}/evidence/upload-url | CUSTOMER |
| POST | /disputes/{id}/evidence | CUSTOMER |
| GET | /ops/disputes?status=&page= | OPS |
| POST | /ops/disputes/{id}/transition | OPS |

Expected errors: 400 validation, 401/403 authentication or
authorization, 404 missing resource or ownership failure,
409 duplicate dispute, illegal transition or version conflict.

Example planned create request:

```json
{
  "transactionId": "tx-5001",
  "reasonCode": "DUPLICATE_CHARGE",
  "amount": 42.50,
  "notes": "Charged twice on 11/24"
}
```

## Configuration

See `.env.example` for all local environment variables.

| Variable | Local value |
|---|---|
| SPRING_DATASOURCE_URL | jdbc:postgresql://localhost:5432/dispute_intake |
| KAFKA_BOOTSTRAP_SERVERS | localhost:9092 |
| LOCALSTACK_ENDPOINT | http://localhost:4566 |
| EVIDENCE_BUCKET | dispute-evidence-dev |
| EVIDENCE_MAX_MB | 10 (current scaffold) |
| JWT_SECRET | Development only |

The reference documentation specifies a 5 MB evidence limit.
The current scaffold uses 10 MB; this discrepancy requires
resolution before evidence functionality is implemented.

The environment file is currently used by Compose and development
scripts. Application-level integration is planned.

Never commit `.env` or production credentials.

## Testing

From the repository root:

```bash
./mvnw -f backend/pom.xml clean verify
cd frontend
npm ci
npm test
npm run lint
npm run build
```

Current tests cover application context startup and frontend
scaffolding. Planned tests include domain rules, Testcontainers
integration tests, concurrency checks and Selenium smoke tests.

## Shutdown

Stop the Java services and frontend with Ctrl+C.
From the repository root:

```bash
bash scripts/dev-down.sh
```

The PostgreSQL volume is preserved.

## CI/CD and deployment

The Jenkinsfile is currently a placeholder. Planned deployment
uses Jenkins, ECR, ECS Fargate, RDS, S3, Kafka and SSM Parameter Store.

## Scope and simplifications

- No real chargeback integration or provisional credit.
- No holiday calendar.
- Development JWTs instead of a full OIDC provider.
- Mock notifications instead of real emails.
- Seeded transaction-service stub.

## References

- [Initialization epic RP-1178](https://evaitcs-dev.atlassian.net/browse/RP-1178)
- [Documentation ticket RP-1207](https://evaitcs-dev.atlassian.net/browse/RP-1207)
- [Confluence project](https://evaitcs-dev.atlassian.net/wiki/spaces/RP/pages/89128961/DisputeIntake+Basak)
- [Reference README](https://evaitcs-dev.atlassian.net/wiki/spaces/RP/pages/89260033/DisputeIntake+Project+README)
- [Core Architecture Reference](https://evaitcs-dev.atlassian.net/wiki/spaces/RP/pages/89292801/DisputeIntake+Core+Architecture+Reference)
- [Contributing](CONTRIBUTING.md)
