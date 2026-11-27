---
name: agent-team-protocol
description: File-based coordination and quality protocol for running several AI coding agents (Claude Code, Cursor, Codex, Gemini, Windsurf and others) on one repository without conflicting edits or losing context between sessions. Use when setting up a project for multi-agent or multi-session work, when resuming work another agent started, or when the user asks for a shared agent log, handoff notes, decision records, open questions or test-quality gates.
---

# Agent Team Protocol

AI coding agents in different tools cannot see each other's memory, terminal or conversation. Even a single agent
loses its context between sessions. This protocol gives every agent the same ground truth through a small set of
Markdown files that live in the repository: a live status board, an append-only log, a handoff note, decision
records, a question board and a test-quality gate.

## When to use

- Setting up a repository where more than one agent (or more than one session) will write code.
- Starting a session in a repository that already has an `agent_team/` folder.
- The user asks for handoff notes, a shared log, decision records or stricter test discipline.

## Installing into a project

1. Copy `template/agent_team/` (including the hidden `.gitattributes`) into the project root.
2. Run `bash agent_team/init.sh --clean` to start with empty boards.
3. Fill in `agent_team/PROJECT_PROFILE.md` (stack, commands, red lines).
4. Add the snippet for each tool from `agent_team/INTEGRATION_GUIDE.md`. For Claude Code, also add the hooks from
   its section 6 so the handoff is loaded automatically and `check.sh` runs before the agent stops.

A filled-in example lives in `examples/todo-api/agent_team/`.

## Session protocol (summary)

Use **lite mode** for small, low-risk tasks when `BOARD.md` shows no other active agent: read `STATE.md` and
`BOARD.md`, do the work, append one log entry, run `check.sh`. Otherwise use **full mode**:

**Start of every session, before writing code**
1. Read `STATE.md` (where the last session stopped) and `BOARD.md` (who is working on what).
2. Read `PROJECT_PROFILE.md` and only the last 5 to 10 entries of `AGENT_LOG.md`.
3. Check `DECISIONS.md` and `AVOID.md` for rules that affect your task. Never override a **[USER]** decision.
4. Answer open questions or blockers addressed to you in `AGENT_QUESTIONS.md`; check `TEST_FINDINGS.md`.
5. Claim your row in `BOARD.md` (agent ID `<tool>-<role>`, for example `claude-code-core`).

**During work**
- Do not edit files another agent has claimed. For parallel agents, use one git worktree or branch per agent.
- Write down any decision that changes a shared contract (API, schema, interface) in `DECISIONS.md` before acting.
- If something is unclear, do not guess: open a question in `AGENT_QUESTIONS.md` (`Blocker: Yes` if it stops you).

**End of every session**
1. Run the project's test command and read the output, including stderr (rules R-1, R-6, R-10).
2. Append a log entry to `AGENT_LOG.md`: `### YYYY-MM-DD HH:MM +ZZZZ - <agent-id>` with Done, Files,
   Phase / Task, **Test status** (the real result) and Notes. Take the time from `date "+%Y-%m-%d %H:%M %z"`.
3. Update `STATE.md` so the next agent can continue by reading only that file.
4. Set your `BOARD.md` row to Done or Idle.
5. Run `bash agent_team/check.sh` and fix every error.

## Quality gate

`TEST_ENGINEERING_GUIDE.md` defines rules R-1 to R-10. The most important ones:
- **R-1:** A reported result is a claim until you run the tests yourself.
- **R-2:** Mutation check: break the code on purpose; a real test must fail.
- **R-9:** The agent that wrote the code cannot be the only one to approve it.
- **R-10:** A new test is accepted only when the whole suite passes with it.

## Files

| File | Purpose | Edit style |
|---|---|---|
| `PROJECT_PROFILE.md` | Stack, commands, plan references, red lines | Edited by the owner |
| `STATE.md` | Handoff note: where we are, what is next | Rewritten at each session end |
| `BOARD.md` | Who is working on what right now | Own row only |
| `AGENT_LOG.md` | Chronological log of finished work | Append-only (union merge) |
| `DECISIONS.md` | Numbered decisions (D-1...) with reasons, plus external sources | Append-only; status may change |
| `AVOID.md` | Known pitfalls and forbidden actions (A-1...) | Append-only |
| `AGENT_QUESTIONS.md` | Questions and blockers (Q-001...) | Append-only; status may change |
| `TEST_ENGINEERING_GUIDE.md` | Test rules R-1 to R-10 and report template | Stable |
| `TEST_FINDINGS.md` | Numbered test findings (T-001...) | Append-only; status may change |
| `INTEGRATION_GUIDE.md` | Snippets, hooks and CI for each tool | Stable |
| `check.sh` | Validates format, numbering and the append-only rule | Tool |
| `init.sh` | Creates missing files and resets the live boards | Tool |

Full rules: `template/agent_team/AGENT_COORDINATION_GUIDE.md`.
