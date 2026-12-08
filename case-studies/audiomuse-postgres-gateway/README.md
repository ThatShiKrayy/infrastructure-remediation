# AudioMuse AI PostgreSQL Gateway Reconciliation

**Incident date:** 2026-12-08

**Publication status:** Case study with sanitized implementation; including the original sanitized Compose diff; raw validation evidence pending.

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

The original troubleshooting session recorded a successful authenticated SQL check, restoration of eight of eight remote sessions, a healthy PostgreSQL container, and an enabled and active reconciliation timer. These are observations from the original session, not independently reproduced tests in this repository. The sanitized implementation is published alongside this document. Raw historical logs have not yet been published.

## Implementation files

- [Reconciliation script](reconcile.sh)
- [systemd service](systemd/audiomuse-gateway-reconcile.service)
- [systemd timer](systemd/audiomuse-gateway-reconcile.timer)
- [HAProxy configuration](gateway/haproxy.cfg)
- [Original sanitized Compose patch](compose/gateway.patch)
- [Validation and deployment notes](VALIDATION.md)

The published configuration uses documentation IP addresses and requires adaptation before deployment.

## Limitations

The gateway is not a redundant database architecture. Gateway or host failure may still interrupt remote access. Recovery behavior under additional subnet changes, concurrent runs, and prolonged dependency failure should be evaluated against the actual implementation before making broader reliability claims.

## Publication checklist

- [x] Document incident and recorded recovery observations.
- [x] Review and publish sanitized reconciliation script, service, timer and HAProxy configuration.
- [x] Review and publish relevant Compose changes.
- [x] Document suggested validation procedure in [VALIDATION.md](VALIDATION.md).
- [ ] Publish sanitized historical evidence and independently reproduce tests.
- [ ] Review licensing of any redistributed upstream material.

## Engineering disclosure

AI assisted the investigation, implementation and documentation. The maintainer directed the deployment and performed operational validation. No live credentials, private network addresses or proprietary source are included in this case study.
