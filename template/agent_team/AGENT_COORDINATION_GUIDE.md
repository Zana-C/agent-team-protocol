# Agent Coordination Guide

> Several AI agents in different tools (Claude Code, Cursor, Codex, Gemini, Windsurf and others) may work on this
> project at the same time or one after another. This guide defines how they see each other's work, avoid
> conflicts and keep a shared quality standard.

---

## 1. Why file-based coordination?

Agents in different tools **cannot share** a conversation context, memory or terminal. A single agent also loses
its context between sessions.

The solution is asynchronous synchronization through shared files in the repository:
- Every agent reads these files before starting.
- Every agent updates them during and after its work.
- Everyone works from the same **single source of truth**, even without a shared context window.
- `check.sh` verifies the files, so the protocol does not depend only on agents remembering the rules.

### Coordination files

| File | Role | Edit style |
|---|---|---|
| [PROJECT_PROFILE.md](PROJECT_PROFILE.md) | Stack, commands, red lines | Edited by the owner |
| [STATE.md](STATE.md) | Handoff note: where the last session stopped, what comes next | Rewritten at session end |
| [BOARD.md](BOARD.md) | Who is working on what right now | Each agent edits only its own row |
| [AGENT_LOG.md](AGENT_LOG.md) | Chronological log of finished work | Append-only |
| [DECISIONS.md](DECISIONS.md) | Numbered decisions with reasons; user decisions marked | Append-only; status may change |
| [AVOID.md](AVOID.md) | Known pitfalls and forbidden actions | Append-only |
| [AGENT_QUESTIONS.md](AGENT_QUESTIONS.md) | Questions and blockers between agents and the user | Append-only; status may change |
| [TEST_ENGINEERING_GUIDE.md](TEST_ENGINEERING_GUIDE.md) | Test rules R-1 to R-10 | Stable |
| [TEST_FINDINGS.md](TEST_FINDINGS.md) | Numbered test and review findings | Append-only; status may change |
| `check.sh` | Validates format, numbering and the append-only rule | Tool |

---

## 2. Core rule

> **No agent starts work without reading `STATE.md` and `BOARD.md`.**
> **No agent considers a task finished until it has appended to `AGENT_LOG.md`, updated `STATE.md` and run
> `check.sh`.**

Persistent knowledge lives only in these files. Do not rely on a tool's private memory for anything the next
agent needs.

---

## 3. Two modes

### Full mode (default for new sessions, larger tasks, parallel agents)
Follow all of section 4.

### Lite mode (small, low-risk tasks in a quiet repository)
Use it when the task touches a few files, changes no shared contract, and `BOARD.md` shows no other active agent.
1. Read `STATE.md` and `BOARD.md`.
2. Do the work and run the fast test command.
3. Append one log entry and run `check.sh`.

If anything turns out larger or riskier than expected, switch to full mode.

---

## 4. Work protocol (full mode)

### Step 1: At the start of every session
1. **Know the project:** read `PROJECT_PROFILE.md` (stack, test command, red lines).
2. **Read the handoff:** read `STATE.md`. It should tell you where things stand without reading anything else.
3. **Check active work:** read `BOARD.md`. Who is working on which files?
4. **Read recent changes:** read only the **last 5 to 10 entries** of `AGENT_LOG.md`, not the whole file.
5. **Check decisions and pitfalls:** scan `DECISIONS.md` and `AVOID.md` for anything that affects your task.
6. **Check open questions:** is a question in `AGENT_QUESTIONS.md` addressed to you, or an open blocker in your
   area? Answer or handle it first.
7. **Check findings:** is there an open `T-xxx` in `TEST_FINDINGS.md` for the area you will touch?
8. **Claim your work:** add or update your row in `BOARD.md`.

### Step 2: During work
- **Avoid conflicts:** do not edit files another agent has claimed. Move to independent work or ask.
- **Record decisions first:** before a decision that affects other agents or a shared contract (API format,
  database schema, shared interface), write it in `DECISIONS.md`.
- **Do not guess:** if something is unclear, open a question (section 6). If it stops you, mark it as a blocker.
- **Follow the test rules** in [TEST_ENGINEERING_GUIDE.md](TEST_ENGINEERING_GUIDE.md), especially the mutation
  check, the stderr check and the whole-suite rule.
- **Record pitfalls:** when you hit a trap the next agent could fall into, add it to `AVOID.md`.

### Step 3: When a change is complete
1. **Run the tests:** run the test command from `PROJECT_PROFILE.md` and note the real result.
2. **Append to the log** at the **end** of `AGENT_LOG.md`:
   ```markdown
   ### YYYY-MM-DD HH:MM +ZZZZ - <agent-id>
   - **Done:** [What was done, short and concrete]
   - **Files:** [Created or changed files]
   - **Phase / Task:** [Related phase or task]
   - **Test status:** [N tests run, all PASS / XX% coverage, or the real failure]
   - **Notes:** [Decisions, open ends]
   ```
3. **Update questions:** mark a blocker or question you opened as Answered or Resolved. Never delete it.
4. **Update your row** in `BOARD.md` to Done or Idle.

### Step 4: At the end of the session
- Rewrite `STATE.md`: current status, what is next, open risks.
- Run `bash agent_team/check.sh` and fix every error it reports.

---

## 5. Parallel agents

The board shows intent; it cannot stop two agents from writing the same file at the same moment. For real
parallel work, isolate the agents in git:

1. **One worktree or branch per agent.** For example
   `git worktree add ../proj-test -b agent/claude-code-test`. Each agent works and commits in its own tree, and
   changes reach the main branch through a merge or pull request. Many tools can do this for you (for example
   Claude Code's worktree isolation for subagents).
2. **Claim before you start.** Commit your `BOARD.md` row on the main branch first (a small commit), so the claim
   is visible to every worktree that pulls.
3. **Merge-friendly files.** `.gitattributes` in this folder sets `merge=union` for `AGENT_LOG.md`, so two agents
   appending log entries never create a merge conflict. The board lives in its own file because a union merge
   would duplicate edited table rows.
4. **One writer per file.** If two agents need the same file, the earlier claim in `BOARD.md` wins (section 8).

---

## 6. Questions and blockers (`AGENT_QUESTIONS.md`)

When a plan, decision or piece of code written by another agent or the user is unclear, **do not assume**:
1. Add a row to the table with the next `Q-XXX` number.
2. Open a question card in the details section:
   - **Reference:** concrete file name plus function or line number.
   - **Blocker:** Yes if it stops your work. Blockers are announcements of a stop as well as questions.
3. The answering agent adds the answer under the card and sets the status to Answered (or Resolved for a
   blocker).
4. **Questions and answers are never deleted (append-only).**

---

## 7. Standards and naming

- **Agent ID:** `<tool>-<focus>`, for example `claude-code-core`, `claude-code-test`, `cursor-frontend`,
  `codex-backend`. A second session of the same tool adds a number: `claude-code-core-2`. Lowercase letters,
  digits and hyphens only. Keep the same ID for the whole session.
- **Timestamp:** `YYYY-MM-DD HH:MM +ZZZZ` (local time with UTC offset), taken from the terminal:
  `date "+%Y-%m-%d %H:%M %z"`. Never estimate the time.
- **Paths:** always relative to the repository root (`src/app.py`, `core/engine.py`).

---

## 8. Conflict resolution

1. If two agents want the same file, the agent whose claim in `BOARD.md` has the earlier timestamp has priority.
2. The second agent moves to another file or sub-task, or asks the user to decide.
3. Where work could overwrite another agent's work, no agent deletes anything unilaterally; it opens a blocker in
   `AGENT_QUESTIONS.md` first.

---

## 9. Decisions

- Decisions in `DECISIONS.md` are numbered `D-1`, `D-2`, and so on, each with a date, the decision and the reason.
- Decisions made by the user are marked **[USER]**. Agents do not override them; they ask instead.
- A decision that changes is not edited or deleted. Add a new decision and mark the old one
  `Superseded by D-n`.

---

## 10. Keeping the log small

The log is append-only, but agents read only its end. When `AGENT_LOG.md` grows past about 400 lines
(`check.sh` warns), move the oldest entries unchanged to `log_archive/YYYY-MM.md` and leave a one-line pointer.
`check.sh` accepts lines removed from the log only if they appear in `log_archive/`.

---

## 11. Closing checklist

Before a phase or critical feature is closed:
1. The relevant unit and integration tests have actually been run and passed (R-1).
2. The test output has been checked for hidden errors (stderr, unhandled errors) (R-6).
3. Every open finding (`T-xxx`) is either resolved or deferred with a written reason.
4. Someone other than the agent that wrote the code has verified it independently (R-9).
5. `STATE.md` describes the new state and `check.sh` passes.
