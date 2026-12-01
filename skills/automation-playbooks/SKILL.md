---
name: automation-playbooks
description: Build reusable automation that is safe to re-run — script contracts, idempotent convergence, dry-run-first mutation, secret references, scheduling on cron/systemd/Task Scheduler, bounded retries and timeouts, structured logs and alert-on-absence, and a runbook per automation. Use when writing or reviewing Ansible playbooks, Python/Bash/PowerShell automation, scheduled or event-triggered jobs, deployment helper scripts, or any script that will run unattended more than once.
---

# Automation Playbooks

An automation earns its place when it is safe to run twice, unattended, by someone who has never read it. Everything else is a script with a schedule and a future incident.

## When to use
- A manual task is repeated more than twice.
- Writing a playbook, cron job, scheduled task, or event-driven workflow.
- A script exists and keeps needing babysitting (partial runs, duplicate effects, silent failures).
- Reviewing automation someone else wrote.

## The contract every automation has
```
Usage:  <invocation> [--dry-run] [--yes] [--verbose]
Inputs:   flags / env vars, with defaults and required-ness stated
Outputs:  what it changes, what it prints, where it logs
Exit:     0 success; non-zero per failure class (documented table)
Lock:     how overlapping runs are prevented
Secrets:  names and source (env / secret store), never values
Disable:  the exact command to stop the schedule
```

If any line is missing, the automation is not finished.

## Idempotency — the whole job
- **Check-then-act**: read current state, converge to target, print `changed` / `unchanged` per step.
- **Ansible**: use native modules with `state`/`creates` semantics; avoid `command`/`shell` unless guarded by `creates` or `changed_when`; handlers for restarts.
- **Files**: write to a temp file and rename (atomic); never append blindly.
- **APIs**: upsert by stable key; treat "already exists" as success, not an error.
- **Databases**: migrations forward-only and idempotent; seeds use upserts.
- **Must prove it**: second consecutive real run reports `unchanged`.

## Dry-run first
Any mutation-capable automation supports `--dry-run` / `check_mode` and prints the planned diff. Destructive actions additionally require explicit `--yes`:
- delete/overwrite of user data
- credential or key rotation
- DNS / firewall / routing changes
- anything against a production host

## Secrets
- Reference only: env var, secret store, or inventory vault. Never inline in scripts, inventories, playbooks, logs, or commit history.
- Fail fast when missing, with the secret's *name* in the message, never its value.
- Log lines redact secret-looking fields.

## Scheduling (name the platform)
- **POSIX cron**: explicit timezone (`CRON_TZ`), absolute paths, minimal `PATH`, output redirected to a log file, `flock` for overlap.
- **systemd timer**: `OnCalendar=` with timezone, `Persistent=true` for missed runs, `RuntimeMaxSec=` timeout, `Requires=` the service.
- **Windows Task Scheduler**: `/RL HIGHEST` only if needed, `/Z` on failure, explicit working directory, `powershell -NoProfile -ExecutionPolicy Bypass -File`, documented disable command.
- Always state: timezone, expected duration, timeout, overlap policy, and where success is recorded.

## Failure handling
- Timeout every external call; no unbounded waits.
- Retries only for transient classes (network, 429/5xx), bounded with exponential backoff + jitter; never retry a validation error.
- Partial failure: either compensate/clean up, or stop with a precise "re-run from step N is safe" message.
- Final exit code says which step failed; stdout carries the last phase marker.

## Observability
- Structured lines per step: timestamp, step, target, result.
- One machine-checkable success marker (a line or a state file).
- Alert on **absence** of the marker, not only on a logged error (silent death is the common case).
- Runtime and result recorded per run so drift is visible.

## Verification checklist
- [ ] `--help` accurate, exit-code table documented
- [ ] dry-run output reviewed against intent
- [ ] real run succeeded
- [ ] second real run reported `unchanged`
- [ ] failure path exercised once (missing secret or bad input) with intended exit code
- [ ] overlap prevented (lock tested by launching twice)
- [ ] runbook: trigger, inputs, secrets, schedule, timeout, logs, alert, disable, rollback

## Anti-patterns
- `curl | bash` as the install step.
- A cron job whose only output is stdout nobody reads.
- Retry loops around a non-idempotent operation (duplicate side effects).
- Secrets in the repo "temporarily".
- One mega-script with no per-step reporting.
- Automating around a bug instead of fixing the bug.
