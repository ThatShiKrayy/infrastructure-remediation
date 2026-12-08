# Validation and deployment notes

## Provenance

The accompanying four implementation files were copied from the deployed Fedora host on 2026-12-08. Two private LAN addresses have been replaced with RFC 5737 documentation addresses (192.0.2.10 for the gateway host and 192.0.2.20 for the allowed worker). No recovery logic was intentionally changed. The published files are examples, not a drop-in deployment.

## Recorded observations

The original incident record reports an authenticated SQL check, eight of eight remote sessions restored, a healthy PostgreSQL container, and an active reconciliation timer. Raw historical output has not yet been included. These results have not been independently reproduced against the sanitized files.

## Suggested verification procedure

Perform destructive recovery tests only in a disposable environment or an approved maintenance window.

1. Adapt the host address, worker ACL, Compose project directory, container and network names. Match the Compose host-port binding to the chosen host address. Verify the actual source address seen by HAProxy; Docker networking can affect it.
2. Run `bash -n reconcile.sh` and validate the HAProxy configuration using the deployed HAProxy image. Confirm the Compose configuration has no direct database host-port publication and that the gateway shares the database network.
3. Install the script with executable permissions at the service's ExecStart path. Install the service and timer, reload systemd, and enable the timer.
4. Check `systemctl status audiomuse-gateway-reconcile.timer` and `journalctl -u audiomuse-gateway-reconcile.service`.
5. Verify authenticated SQL from an authorized client, rejection from a disallowed source, and internal application database connectivity.
6. In a test environment, remove the gateway container and confirm the timer recreates it without recreating PostgreSQL. Verify SQL again. Test a missing host address and unavailable Docker daemon separately; the script should defer recovery.
7. Confirm healthy gateway runs do not recreate the container.

## Known limitations

- A running container with an assigned network IP is sufficient for the script to exit successfully; it does not verify listener reachability, backend health, or authenticated SQL.
- HAProxy's PostgreSQL protocol check is not an authenticated application query.
- The bind address is static; a new subnet still requires configuration changes.
- Docker unavailability is treated as a quiet deferral. Missing LAN addresses are logged as deferrals.
- The NETWORK variable is declared but the network name is hardcoded in the inspect template.
- The service orders itself after Docker and network-online targets but does not require or start them.
- The gateway is a single point of failure, and force-recreation can interrupt sessions.
- The original sanitized [Compose diff](compose/gateway.patch) documents the gateway integration and local PostgreSQL image tag. The full base Compose file, image digest, and local image build provenance are not included; this case study is not a complete deployable stack. The local tag is not proof of immutable image pinning.
