# Agent Team Protocol

A plug-and-play, file-based protocol for running several AI coding agents (Claude Code, Cursor, Codex, Gemini,
Windsurf and others) on the same repository without conflicting edits, lost context or unverified "all tests pass"
claims. It also works for a single agent across many sessions.

## Why

Agents in different tools cannot share memory, and a single agent forgets everything between sessions. Instead of
hoping each agent reconstructs the situation, the protocol keeps the ground truth in the repository itself:

- **Where the last session stopped:** a short handoff note (`STATE.md`)
- **Who is working on what right now:** a live board (`BOARD.md`)
- **What happened and why:** an append-only log and numbered decision records
- **What is still unclear:** a two-way question board instead of guessing
- **Whether the work is actually done:** test rules with mutation checks and independent sign-off

And it does not rely only on agents remembering the rules: `check.sh` validates the files, and it can run as a
Claude Code hook or in CI.

## How I use it

I build my projects with AI agents, often more than one on the same repository: for example one Claude Code
session implementing a feature and another agent (in Claude Code, Cursor or Antigravity) reviewing and testing
it. Two problems kept coming back:

1. **Context loss.** A new session or a different tool started from zero and re-made decisions that had already
   been settled, sometimes ones I had made myself.
2. **Unverified success.** "All tests pass" from the agent that wrote the code was not evidence. Tests could be
   green without checking anything that mattered.

The protocol is my answer to both. Every session starts from `STATE.md` and the board, decisions I make are
marked **[USER]** so agents ask instead of overriding them, and a phase is closed only after a different agent
has run the suite itself and checked that the important tests can fail (rules R-1, R-2, R-9).

## Quick start

```sh
cp -r template/agent_team /path/to/your/project/
cd /path/to/your/project
bash agent_team/init.sh --clean
bash agent_team/check.sh
```

Then fill in `agent_team/PROJECT_PROFILE.md` and add the snippet for your tool from
`agent_team/INTEGRATION_GUIDE.md`. For Claude Code, the same guide has hooks that load the handoff note at session
start and run `check.sh` before the agent stops. As a Claude Code skill, place this folder under `.claude/skills/`
(project) or `~/.claude/skills/` (user); `SKILL.md` tells the agent how to use it.

## Example

[`examples/todo-api/agent_team/`](examples/todo-api/agent_team/) shows the files after two days of work on a
small fictional API, with two agents:

- `claude-code-core` builds task pagination and asks the user about page size (Q-001).
- `cursor-test` runs a mutation check, finds that the pagination test passes even when paging is broken (T-001),
  and does not approve the phase.
- The user decides on cursor pagination (D-3, marked [USER]), which supersedes the earlier choice (D-2).
- The test is rewritten, `cursor-test` verifies independently, and `STATE.md` hands P3 to the next session.

## What `check.sh` checks

| Check | Result |
|---|---|
| Log entry headers follow `### YYYY-MM-DD HH:MM +ZZZZ - <agent-id>` | Error |
| Every log entry has a **Test status** line | Error |
| Log entries were not edited or removed (compared with git; moving them to `log_archive/` is allowed) | Error |
| Question, finding, decision and pitfall IDs are unique | Error |
| Every question and finding in a table has a detail card | Error |
| IDs are sequential; log entries are in time order | Warning |
| Board rows still Active after 24 hours; unfilled `STATE.md` or profile; log longer than 400 lines | Warning |

The checker only reads files. It was itself tested by breaking the example on purpose (deleted and edited log
lines, bad headers, missing test status, duplicate IDs, missing cards) and confirming that each case fails.

## The four pillars

1. **Single source of truth.** Every agent reads the same state, board and log before starting.
2. **Conflict prevention.** Agents claim work on the board; parallel agents work in separate git worktrees, and
   the log merges without conflicts (`merge=union`).
3. **No assumptions.** Uncertainty becomes a numbered question with a concrete reference, not a guess.
4. **Uncompromising quality.** Rules R-1 to R-10: run the tests yourself, prove tests can fail (mutation check),
   read stderr, keep tests hygienic, and never approve your own work alone.

## Layout

```text
agent-team-protocol/
├── SKILL.md                         # Instructions for Claude Code (skill format)
├── README.md                        # This file
├── LICENSE
├── examples/todo-api/agent_team/    # Filled-in example (fictional project)
└── template/agent_team/             # Copy this folder into a project
    ├── PROJECT_PROFILE.md           # Stack, commands, red lines (fill in)
    ├── STATE.md                     # Handoff note for the next session
    ├── BOARD.md                     # Who is working on what right now
    ├── AGENT_LOG.md                 # Append-only chronological log
    ├── DECISIONS.md                 # Numbered decisions and external sources
    ├── AVOID.md                     # Known pitfalls, including supply-chain rules
    ├── AGENT_QUESTIONS.md           # Questions and blockers
    ├── AGENT_COORDINATION_GUIDE.md  # The full protocol (full and lite mode, parallel agents)
    ├── TEST_ENGINEERING_GUIDE.md    # Test rules R-1 to R-10
    ├── TEST_FINDINGS.md             # Numbered test findings
    ├── INTEGRATION_GUIDE.md         # Snippets for each tool, Claude Code hooks, CI
    ├── check.sh                     # Validates the files
    ├── init.sh                      # Creates and resets the boards
    └── .gitattributes               # Union merge for the log
```

## License

MIT. See [LICENSE](LICENSE).
