# AudioMuse AI PostgreSQL Gateway Reconciliation

**Incident date:** 2026-12-08

**Publication status:** Case study; implementation pending source review.

## Incident

Following a LAN subnet change, Docker attempted to publish PostgreSQL on an unavailable host address. Network endpoint initialization failed, internal database name resolution was disrupted, and Gunicorn workers repeatedly failed.

## Remediation

The remediation removed direct host-port publication from PostgreSQL and introduced a separate HAProxy database gateway. A reconciliation script, systemd service, and timer were installed to manage gateway recovery. The database remained on the internal container network. The deployment also pinned the existing PostgreSQL image.

## Architecture

```mermaid
flowchart LR
  App[Application] --> DB[PostgreSQL]
  Client[Remote clients] --> Gateway[HAProxy gateway]
  Gateway --> DB
  Timer[systemd timer] -.-> Reconcile[Reconciliation script]
  Reconcile -.-> Gateway
```

## Recorded validation

The original troubleshooting session recorded a successful authenticated SQL check, restoration of eight of eight remote sessions, a healthy PostgreSQL container, and an enabled and active reconciliation timer. These are observations from the original session, not independently reproduced tests in this repository. Raw logs and implementation files have not yet been published.

## Limitations

The gateway is not a redundant database architecture. Gateway or host failure may still interrupt remote access. Recovery behavior under additional subnet changes, concurrent runs, and prolonged dependency failure should be evaluated against the actual implementation before making broader reliability claims.

## Publication checklist

- [x] Document incident and recorded recovery observations.
- [ ] Review and sanitize reconciliation script, service, timer, HAProxy configuration, and relevant Compose changes.
- [ ] Publish reproducible validation procedure and sanitized evidence.
- [ ] Review licensing of any redistributed upstream material.

## Engineering disclosure

AI assisted the investigation, implementation and documentation. The maintainer directed the deployment and performed operational validation. No live credentials, private network addresses or proprietary source are included in this case study.
