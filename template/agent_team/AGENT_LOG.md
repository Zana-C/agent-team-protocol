# Agent Log

> Chronological record of finished work. Protocol: [AGENT_COORDINATION_GUIDE.md](AGENT_COORDINATION_GUIDE.md).
>
> - **Append-only:** existing entries are never deleted or edited. New entries go at the end of the file.
> - Read only the last 5 to 10 entries. Old entries move unchanged to `log_archive/YYYY-MM.md` (guide, section 10).
> - Take the time from `date "+%Y-%m-%d %H:%M %z"`. Every entry needs a **Test status** line.
> - Blockers go to [AGENT_QUESTIONS.md](AGENT_QUESTIONS.md) with `Blocker: Yes`.

<!--
Entry template:

### YYYY-MM-DD HH:MM +ZZZZ - <agent-id>
- **Done:** [What was done, short and concrete]
- **Files:** [Created or changed files]
- **Phase / Task:** [Related phase or task]
- **Test status:** [N tests run, all PASS / XX% coverage, or the real failure]
- **Notes:** [Decisions, open ends]
-->
