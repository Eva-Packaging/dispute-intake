# Contributing to DisputeIntake

## Getting started

Follow the prerequisites and quick-start instructions in README.md.
Confirm local infrastructure and application health before making
changes.

## Branch naming

Use the following convention for new feature branches:

```text
feature/RP-<key>-short-desc
```

Example:

```text
feature/RP-1207-project-documentation
```

Existing initialization branches retain their original names
until their pull requests are reviewed.

## Commit messages

Use Conventional Commits and include the Jira issue key.

Examples:

```text
feat(dispute): RP-1225 add dispute listing endpoint
fix(infra): RP-1206 correct startup configuration
docs: RP-1207 update project documentation
test(dispute): RP-1227 add integration coverage
```

## Development workflow

1. Review the Jira ticket and acceptance criteria.
2. Create a dedicated branch from the appropriate base.
3. Implement only the ticket scope.
4. Run relevant tests and update documentation.
5. Commit and push the branch.
6. Open a pull request and request review.
7. Merge only after required approval and checks.

For dependent work, use a stacked pull request against the
dependency branch. Retarget after the dependency is merged
and verify the resulting diff.

## Validation

Backend:

```bash
./mvnw -f backend/pom.xml clean verify
```

Frontend:

```bash
cd frontend
npm ci
npm test
npm run lint
npm run build
```

Use mvnw.cmd instead of mvnw in Windows PowerShell.

## Pull request checklist

- [ ] Jira issue key and link included.
- [ ] Changes match the acceptance criteria.
- [ ] Relevant tests pass.
- [ ] Documentation reflects actual implementation.
- [ ] No credentials, .env files or generated build artifacts.
- [ ] Shell scripts use LF line endings.
- [ ] Dependencies and known limitations documented.
- [ ] Required reviewers requested.
- [ ] No direct push to protected main.

## Architecture decisions

Record significant architectural decisions in docs/adr
using the provided template.

## Security

Never commit real credentials or production secrets.
Use .env.example for safe development defaults.
