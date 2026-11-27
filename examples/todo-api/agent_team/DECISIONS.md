# Decisions

> Numbered decisions. Append-only. User decisions are marked **[USER]**.

### D-1 - Use uv for dependencies - 2026-03-09
- **Decision:** Dependencies are managed with uv and locked in `uv.lock`.
- **Reason:** One fast tool for environments and locking; reproducible CI.
- **Made by:** [USER]
- **Status:** Active

### D-2 - Offset pagination for task lists - 2026-03-11
- **Decision:** `GET /v1/tasks` takes `limit` and `offset`.
- **Reason:** Simplest option for the first version.
- **Made by:** claude-code-core
- **Status:** Superseded by D-3

### D-3 - Cursor pagination with a page size limit of 100 - 2026-03-12
- **Decision:** `GET /v1/tasks` takes `limit` (max 100) and an opaque `cursor`; responses include `next_cursor`.
- **Reason:** Offsets skip or repeat items when tasks are added during paging (Q-001).
- **Made by:** [USER]
- **Status:** Active

### D-4 - Store due dates as timestamptz in UTC - 2026-03-12
- **Decision:** `tasks.due_at` is `timestamptz`; the API accepts and returns ISO 8601 with an offset.
- **Reason:** Users are in different time zones; naive timestamps caused reminder bugs in an earlier prototype.
- **Made by:** claude-code-core
- **Status:** Active

---

## External Sources (Provenance)

| Item | Source | License | Used in |
| :--- | :--- | :--- | :--- |
| Cursor encoding helper pattern | FastAPI documentation example | MIT | `app/pagination.py` |
