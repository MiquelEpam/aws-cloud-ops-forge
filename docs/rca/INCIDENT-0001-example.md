# INCIDENT-0001 (example) - Opsgenie alert storm

## Summary
- **Incident**: INCIDENT-0001
- **Start/End**: 2026-04-23 10:05 UTC / 10:35 UTC
- **Customer impact**: On-call paged repeatedly; delayed response to real alerts.
- **Detection**: Opsgenie showed repeated alerts for same CloudWatch alarm.
- **Severity**: P3

## Timeline
- T0: CloudWatch alarm flapped (threshold too tight).
- T+5m: Opsgenie created multiple alerts (missing dedupe alias).
- T+10m: IC tuned alarm evaluation window.
- T+30m: Noise reduced; monitoring stable.

## Root cause
- Threshold and window too sensitive + missing dedupe strategy.

## Mitigation
- Added stable alias and tuned CloudWatch alarm evaluation.

## Corrective actions
- [ ] Add alert dedupe + auto-close patterns.
- [ ] Add runbook links and severities.

