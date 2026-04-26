# Claude Team Collaboration Harness v3.2

A lightweight collaboration harness for running a Claude Code team as a **Supervisor + Executor** workflow.

This repo is a shareable template for turning messy human requests into auditable task cards, routing them through role-specific execution, and verifying the result before it is marked done.

## What It Is

This harness uses two live agent sessions:

- **Supervisor**: talks to the human, opens cards, dispatches work, verifies delivery, and keeps the Kanban board honest.
- **Executor**: does the work by temporarily adopting one role per card.

The Executor can act through these roles:

- TeamLead
- Auditor
- PromptEngineer
- InfraBuilder
- Evaluator
- Researcher
- IntegrationTester
- Evolver

The key idea is simple: one agent should not both do the work and approve the work. The system keeps intent, execution, trace, and verification separated enough that a human can inspect what happened.

## Why This Exists

LLM coding sessions often fail in familiar ways:

- The agent claims a task is done, but no file actually changed.
- Work proceeds from a plausible assumption instead of observable evidence.
- Several fixes stack up before anyone checks whether the user-facing symptom changed.
- Context grows until nobody knows which rule is current.

This harness counters those failure modes with cards, explicit roles, ACK handshakes, watcher-assisted dispatch, trace logs, and review gates.

## Repository Layout

```text
agents/              Supervisor and Executor operating rules
roles/               Role definitions used by the Executor
skills/              Reusable operating procedures
cards/               Active task cards
archive/             Closed cards and Evolver proposals
bin/                 Local scripts for dispatch, watcher, sync, audit logs
shared/              Pending signals, ACKs, watcher state
trace/               Tool/action trace logs
.claude/commands/    Optional Claude command shortcuts
launchers/           macOS/iTerm launcher
knowledge/           Public placeholder notes for harness evolution
```

Runtime files are intentionally ignored by git.

## Quick Start

Requirements:

- macOS
- Claude CLI available as `claude`
- iTerm, if you want to use `launchers/Launch_v3.2.command`
- Optional: `fswatch` for faster pending-file detection

Start the two-session workflow:

```bash
chmod +x launchers/Launch_v3.2.command
./launchers/Launch_v3.2.command
```

Manual flow:

```bash
bin/watcher-ensure.sh
```

Then open one Claude session as Supervisor and another as Executor, using `CLAUDE.md`, `agents/supervisor.md`, and `agents/executor.md` as the startup instructions.

## Core Workflow

1. Human gives a request to Supervisor.
2. Supervisor creates `cards/CARD-XXX.md` from `cards/_template.md`.
3. Supervisor writes a dispatch packet to `shared/.pending_executor`.
4. Executor writes an ACK file, reads the card, performs the work, and appends `[DONE]`.
5. Executor writes `shared/.pending_supervisor`.
6. Supervisor verifies real deliverables, runs the relevant gates, and either passes or rejects the card.

## Public Version Notes

This public version is sanitized:

- No private card history.
- No local trace logs.
- No ACK or watcher runtime files.
- No absolute local machine paths.
- No private project names or source materials.

See `docs/sanitization.md` for the publishing checklist used for this copy.

## GitHub Description

`A two-agent Claude Code collaboration harness with Kanban task cards, role-based execution, watcher dispatch, ACK handshakes, and verification gates.`
