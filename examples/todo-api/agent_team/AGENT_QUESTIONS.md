# Agent Questions

## 1. Question Table

| ID | Date | Asked by | To | Reference | Summary | Blocker? | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Q-001 | 2026-03-11 | claude-code-core | User | `app/routes/tasks.py::list_tasks` | Page size limit and pagination style | No | Answered |

---

## 2. Question Details

### Q-001 - Page size limit and pagination style

- **Date:** 2026-03-11 10:10 +0100
- **Asked by:** claude-code-core
- **To:** User
- **Reference:** `app/routes/tasks.py::list_tasks`
- **Blocker:** No
- **Question:** The plan does not say how large a page may be. Offset pagination is in place (D-2); should we keep
  it, and what is the maximum `limit`?

**Answer** (User, 2026-03-12 09:30 +0100):
Use cursor pagination, max 100 per page. Offsets will break once tasks are shared. Recorded as D-3.
