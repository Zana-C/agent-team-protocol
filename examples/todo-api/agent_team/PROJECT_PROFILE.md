# Project Profile

> Example project for the Agent Team Protocol. The project, agents and events are fictional.

## 1. General

- **Project name:** todo-api
- **Short description:** A small REST API for to-do lists with user accounts.
- **Languages and main frameworks:** Python 3.12, FastAPI, SQLAlchemy 2, PostgreSQL 16
- **Package / dependency manager:** uv (`pyproject.toml`, `uv.lock`)

## 2. Standard Commands

| Task | Command | Notes |
| :--- | :--- | :--- |
| **Setup** | `uv sync` | |
| **Run (dev)** | `uv run fastapi dev app/main.py` | |
| **Tests (fast / unit)** | `uv run pytest tests/unit -q` | |
| **Tests (full suite)** | `uv run pytest --cov=app --cov-branch` | Needs the test database from `docker compose up db` |
| **Lint / format** | `uv run ruff check . && uv run ruff format --check .` | |

## 3. Plan and Roadmap References

- **Main plan / task list:** `docs/PLAN.md` (phases P1 to P4)
- **Other agent instruction files:** `CLAUDE.md`, `.cursor/rules/agent_team.mdc`

## 4. Red Lines

1. Public API responses stay backward compatible within `/v1`.
2. Database changes go through Alembic migrations only, with a decision in `DECISIONS.md`.
3. No new dependencies without the user's approval.
4. Run the full test suite after every change (R-10).
