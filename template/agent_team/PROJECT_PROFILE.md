# Project Profile

> One-page technical identity of the project for every agent: stack, commands, plan references and red lines.
> Fill this in once per project and keep it current. Replace every `[...]`.

---

## 1. General

- **Project name:** [...]
- **Short description:** [What the project does, one or two sentences]
- **Languages and main frameworks:** [for example Python 3.12 + FastAPI, TypeScript + React, Rust]
- **Package / dependency manager:** [for example uv / pip, npm / pnpm, cargo, maven]

---

## 2. Standard Commands

| Task | Command | Notes |
| :--- | :--- | :--- |
| **Setup** | `[...]` | Environment and dependencies |
| **Run (dev)** | `[...]` | |
| **Tests (fast / unit)** | `[...]` | Run before every log entry |
| **Tests (full suite)** | `[...]` | Required by R-10 before closing a task |
| **Lint / format** | `[...]` | |
| **Build** | `[...]` | |

---

## 3. Plan and Roadmap References

- **Main plan / task list:** [for example `SPECIFICATION.md`, `PLAN.md`, `docs/`]
- **Progress tracking:** [phases, milestones, issues]
- **Other agent instruction files:** [for example `CLAUDE.md`, `AGENTS.md`, `.cursor/rules/`]

---

## 4. Red Lines

Rules every agent must follow when writing code:
1. [for example: public API responses stay backward compatible; JSON schemas do not break]
2. [for example: never touch `migrations/` without a recorded decision in DECISIONS.md]
3. [for example: no new dependencies without the user's approval]
4. Run the full test suite after every change and confirm there is no regression (R-10).
