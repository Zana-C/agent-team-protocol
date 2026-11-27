# Integration Guide

After copying `agent_team/` into the project, add the matching snippet to each AI tool's instruction file.
Every snippet points to the same files, so agents in different tools follow the same protocol. Sections 6 and 7
make the rules enforced instead of only written down.

---

## 1. Claude Code

Add this section to `CLAUDE.md` in the project root:

```markdown
## Multi-agent coordination protocol
- This project uses `agent_team/` for multi-agent and multi-session coordination.
- Session start: read `agent_team/STATE.md` and `agent_team/BOARD.md`; for larger tasks also
  `agent_team/PROJECT_PROFILE.md`, the last entries of `agent_team/AGENT_LOG.md`, `agent_team/DECISIONS.md` and
  `agent_team/AVOID.md`.
- Task start: claim your row in `agent_team/BOARD.md` (ID: `claude-code-<role>`).
- Task end: run the tests and follow `agent_team/TEST_ENGINEERING_GUIDE.md` (R-1 to R-10), append a log entry
  with the real test result, update `agent_team/STATE.md`, set your row to Done, run `bash agent_team/check.sh`.
- If something is unclear, do not assume; open a question in `agent_team/AGENT_QUESTIONS.md`.
```

Optionally install the protocol as a skill: copy the `agent-team-protocol/` folder (with `SKILL.md`) to
`.claude/skills/` in the project or to `~/.claude/skills/`.

---

## 2. Codex, Gemini CLI and other `AGENTS.md` tools

Add the same section to `AGENTS.md` (or `GEMINI.md` for Gemini CLI) in the project root, replacing the ID
prefix with the tool name (`codex-<role>`, `gemini-<role>`).

---

## 3. Cursor

Add this to `.cursor/rules/agent_team.mdc` (or the legacy `.cursorrules`):

```markdown
You are collaborating with a multi-agent team.
Always follow the protocol in `agent_team/AGENT_COORDINATION_GUIDE.md`.
Before making changes:
- Read `agent_team/STATE.md` and `agent_team/BOARD.md` to see ongoing work and avoid conflicting edits.
- Check `agent_team/PROJECT_PROFILE.md`, `agent_team/DECISIONS.md` and `agent_team/AVOID.md`.
- Claim your row in `agent_team/BOARD.md`. Your agent ID is `cursor-<role>`.
After changes:
- Append your work and the real test result to `agent_team/AGENT_LOG.md`.
- Update `agent_team/STATE.md` and run `bash agent_team/check.sh`.
- Follow the mutation, stderr and whole-suite rules in `agent_team/TEST_ENGINEERING_GUIDE.md`.
```

---

## 4. Antigravity

Create `.agents/rules/agent_team.md`:

```markdown
# Agent team coordination rules

Before starting any task:
1. Read `agent_team/STATE.md`, `agent_team/BOARD.md` and `agent_team/PROJECT_PROFILE.md`.
2. Follow `agent_team/AGENT_COORDINATION_GUIDE.md` and claim your row in `agent_team/BOARD.md`.
3. After meaningful changes, run the tests, append a log entry to `agent_team/AGENT_LOG.md`, update
   `agent_team/STATE.md` and run `bash agent_team/check.sh`.
4. Apply the rules in `agent_team/TEST_ENGINEERING_GUIDE.md` (R-1 to R-10) when writing or verifying tests.
```

---

## 5. Windsurf, Cline, Roo Code, GitHub Copilot

Add to the rules file or custom instructions:

```text
This repository uses a multi-agent coordination protocol in agent_team/. Before starting, read
agent_team/STATE.md and agent_team/BOARD.md and claim your row. When you finish, append a log entry with the
real test result to agent_team/AGENT_LOG.md, update agent_team/STATE.md and run bash agent_team/check.sh.
Follow agent_team/TEST_ENGINEERING_GUIDE.md for test quality. Do not guess; ask in agent_team/AGENT_QUESTIONS.md.
```

---

## 6. Claude Code hooks (enforcement)

Hooks run automatically, so the agent does not have to remember. Add this to `.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "cd \"$CLAUDE_PROJECT_DIR\" && cat agent_team/STATE.md agent_team/BOARD.md"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash \"$CLAUDE_PROJECT_DIR/agent_team/check.sh\" --hook"
          }
        ]
      }
    ]
  }
}
```

- **SessionStart:** the handoff note and the board are added to the agent's context at the start of every
  session.
- **Stop:** when the agent tries to finish, `check.sh --hook` runs. On errors (broken log entry, missing test
  status, edited history, duplicate IDs) it exits with code 2, and Claude Code sends the error list back to the
  agent to fix. The check never blocks twice in a row (`stop_hook_active`), so it cannot loop.

If another tool you use supports hooks, it can run the same `bash agent_team/check.sh` command at the end of a
task; adapt the configuration to that tool. Exit code 2 and the stdin field `stop_hook_active` are Claude Code
conventions; other tools can use the plain `check.sh` exit code (0 or 1).

---

## 7. CI check (GitHub Actions)

Run the checker on every pull request, comparing against the target branch so edited log history is caught:

```yaml
# .github/workflows/agent-team.yml
name: agent-team
on: [pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - run: bash agent_team/check.sh
        env:
          AGENT_TEAM_BASE: origin/${{ github.base_ref }}
```
