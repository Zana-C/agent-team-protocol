# Test Findings

## 1. Findings Summary

| ID | Date | Severity | Area / module | Short description | Owner | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| T-001 | 2026-03-11 | High | `tests/unit/test_tasks.py` | Pagination test passes even when paging is broken | claude-code-core | Resolved |
| T-002 | 2026-03-11 | Low | `tests/conftest.py` | Database fixture recreates the schema for every test | claude-code-core | Deferred: P4 |

---

## 2. Finding Details

### T-001 - Pagination test passes even when paging is broken

- **Date:** 2026-03-11 15:20 +0100
- **Found by:** cursor-test
- **Severity:** High
- **Location:** `tests/unit/test_tasks.py::test_list_tasks_paginates`
- **Evidence:** Changed `offset` to `offset + 1` in `list_tasks`; `uv run pytest tests/unit -q` still passed
  (38/38). Reverted and confirmed with `git diff`.
- **Expected vs actual:** The test should compare returned task IDs; it only checks `status_code == 200` and the
  list length.
- **Suggested fix:** Assert exact IDs on page 1 and page 2 and that pages do not overlap.
- **Status:** Resolved (2026-03-12, new test in `tests/unit/test_pagination.py`, mutation check red)

### T-002 - Database fixture recreates the schema for every test

- **Date:** 2026-03-11 15:25 +0100
- **Found by:** cursor-test
- **Severity:** Low
- **Location:** `tests/conftest.py::db_session`
- **Evidence:** Full suite takes 48 s; 41 s of it is `create_all` and `drop_all`.
- **Expected vs actual:** Schema once per session, rollback per test.
- **Suggested fix:** Session-scoped engine fixture plus the transaction rollback from A-1.
- **Status:** Deferred: P4
