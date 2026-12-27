# DisputeIntake - Core Architecture

Based on the Confluence Core Architecture Reference.
This document describes the target architecture, not a claim
that all components have been implemented.

## 1. Purpose and scope

Allow customers to dispute transactions they own, capture
structured reasons and evidence, and let operations staff
manage cases with a complete audit trail.

The target is a production-patterned learning proof of concept.

## 2. Context diagram

```mermaid
flowchart TD
    User[Customer / OPS] --> UI[React TypeScript SPA]
    UI -->|HTTPS JWT| DS[dispute-service]
    DS -->|REST| TS[transaction-service]
    TS --> TDB[(transactions)]
    DS --> DDB[(disputes)]
    DS --> S3[S3 evidence]
    DDB --> Outbox[Outbox publisher]
    Outbox --> Kafka[dispute-events]
    Kafka --> NS[notification-service]
    NS --> NDB[(notifications)]
```

## 3. Service boundaries

- transaction-service owns transactions and ownership data.
  GET /transactions/{id}. It knows nothing about disputes.
- dispute-service owns disputes, evidence metadata, history
  and outbox events. It is the sole writer of its database.
- notification-service consumes events and owns notifications.
  It does not call dispute-service.

Each service has its own schema, Dockerfile and deployment
boundary.

## 4. Domain model

```text
Dispute (aggregate root)
  id, transactionId, customerId, reasonCode, notes,
  amount NUMERIC(12,2), status, outcome NULL,
  dueDate, version (@Version), createdAt
  0..n Evidence (s3Key, filename, note)
  1..n StatusHistory (from, to, actor, at, note)

OutboxEvent
  id UUID, aggregateId, type, payload JSONB,
  createdAt, publishedAt NULL

Notification
  eventId PK, customerId, message, createdAt
```

Partial unique index:

```sql
UNIQUE (transaction_id) WHERE status <> 'RESOLVED'
```

## 5. Business rules

1. Caller must own the transaction; otherwise return 404.
2. Only one open dispute per transaction; duplicates return 409.
3. Reason code is an enum. OTHER requires notes.
   Notes are length-capped.
4. Amount must be positive and no greater than the transaction
   amount. Use BigDecimal.
5. Allowed transitions: RAISED -> UNDER_REVIEW -> RESOLVED.
   Illegal transitions return 409.
6. Only OPS can transition. Resolution requires APPROVED or
   REJECTED outcome and a note.
7. Evidence accepts PDF, PNG and JPG with size and count limits.
8. Every transition records status history in the same transaction.

## 6. Status machine

```mermaid
stateDiagram-v2
    [*] --> RAISED
    RAISED --> UNDER_REVIEW
    UNDER_REVIEW --> RESOLVED
    RESOLVED --> [*]
```

The DisputeStatus enum provides a canMoveTo method.
RESOLVED has no outgoing transitions.

## 7. Request flow

1. SPA submits a request with a Bearer JWT.
2. Spring Security validates the token and role.
3. dispute-service calls transaction-service with a two-second
   timeout, circuit breaker and fail-closed behavior.
4. Validate ownership, amount, reason and duplicate constraints.
5. Insert Dispute, initial StatusHistory and OutboxEvent in
   one database transaction.
6. Publish the outbox event to Kafka and mark publishedAt.
7. notification-service stores a message unless eventId exists.

Evidence flow: request presigned PUT URL, upload directly to S3,
then register evidence metadata.

## 8. Messaging

- Topic: dispute-events; key: disputeId.
- Event types: DisputeRaised, DisputeStatusChanged,
  DisputeResolved.
- Producer: acks=all, idempotence enabled.
- Delivery: at least once.
- Consumer: manual acknowledgement after database commit.
- eventId primary key provides consumer idempotency.
- Three retries followed by dispute-events.DLT.

## 9. Deployment (AWS target)

| Concern | Choice |
|---|---|
| Compute | ECS Fargate, ALB path routing |
| Database | RDS PostgreSQL |
| Evidence | Private S3, presigned URLs, encryption |
| Frontend | S3-hosted SPA, optional CloudFront |
| Messaging | MSK or containerized Kafka |
| Images | ECR |
| Secrets | SSM Parameter Store |
| Monitoring | CloudWatch and Spring Actuator |

AWS deployment is not implemented in the initialization phase.

## 10. Security

- Spring Security resource server with JWT sub and roles claims.
- Ownership failures return 404.
- OPS endpoints require OPS authorization.
- Private evidence bucket and short-lived presigned URLs.
- Content type and file size validation.
- Bean Validation, domain validation and parameterized JPA.
- Development tokens replace a full OIDC provider.

The current development script emits a singular role claim.
It must be aligned with the target roles claim contract
before authentication integration.

The reference README specifies a 5 MB evidence limit, while
the current environment scaffold uses 10 MB. Resolve this
before implementing evidence validation.

## 11. CI/CD

Target Jenkins pipeline:

Checkout -> Maven verify -> frontend tests and build ->
Docker build -> ECR push -> ECS deployment -> health smoke tests.

Only main deploys. The current Jenkinsfile is a placeholder.

## 12. Testing strategy

- Unit: transitions, ownership, amount and reason rules.
- Slice: DataJpaTest and WebMvcTest.
- Integration: Testcontainers, concurrent duplicate creation,
  optimistic locking and duplicate event handling.
- E2E: Selenium flow for raising and resolving a dispute.

## 13. Failure modes

| Failure | Expected behavior |
|---|---|
| Kafka unavailable | Outbox retains events |
| Duplicate event | Ignore using eventId |
| Concurrent duplicate dispute | Unique index rejects second request with 409 |
| Concurrent OPS updates | Second update returns 409 |
| Transaction service unavailable | Reject create; reads unaffected |
| Abandoned evidence upload | No metadata; lifecycle cleanup |

## 14. Observability

Target correlation IDs in MDC and headers, dispute counters,
illegal transition and conflict counters, outbox lag metrics
and alerts when DLT depth exceeds zero.

## 15. Possible extension

A scheduled SLA job may compare dueDate and alert operations.
Regulatory-style business-day deadlines are inspiration,
not implemented compliance functionality.

## 16. Simplifications

No real chargeback integration, provisional credit, holiday
calendar, full OIDC provider, real notifications or load testing.
The transaction service is a planned seeded stub.

## 17. Repository layout

```text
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
infra/docker/
infra/aws/
docker-compose.yml
Jenkinsfile
README.md
CONTRIBUTING.md
```

## Reference

[Confluence Core Architecture Reference](https://evaitcs-dev.atlassian.net/wiki/spaces/RP/pages/89292801/DisputeIntake+Core+Architecture+Reference)
