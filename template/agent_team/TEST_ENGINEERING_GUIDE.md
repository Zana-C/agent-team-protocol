# Test Engineering Guide

> Rules R-1 to R-10 bind every agent doing test or review work (agent ID `<tool>-test`, for example
> `claude-code-test`). Some rules, especially **R-5, R-9 and R-10**, also bind **every agent that writes code or
> makes architectural decisions**.

---

## 1. Rules

### R-1: No reported result is true until it has been run
"All tests pass, 92% coverage" from another agent is a **claim**, not evidence.
- In every review session, run the relevant suite yourself from the terminal, using the command in
  `PROJECT_PROFILE.md`. Typical examples:
  - Python: `pytest --cov=. -v`
  - Node/TS: `npm test` or `npx vitest run --coverage`
  - Go: `go test -v -cover ./...`
  - Java: `mvn clean verify` or `./gradlew test`
  - Rust: `cargo test`
- Compare the real numbers with the claimed ones. A mismatch is a finding (`T-xxx`).

### R-2: A test is real only if it turns red when the code breaks (mutation check)
Every new or suspicious critical test goes through a mutation check:
1. Temporarily break the production logic on purpose (for example `if cond:` to `if not cond:`, or change a
   return value).
2. Run the test. It **must fail**.
3. If it still passes, the test is vacuous and must be rewritten.
4. Afterwards, confirm with `git diff` (or `git checkout -- <file>`) that the production code is fully restored.
   This step is never skipped.
5. For larger code bases, use a mutation testing tool instead of manual edits: `mutmut` (Python),
   Stryker (JavaScript/TypeScript, C#), `cargo-mutants` (Rust), PIT (Java), `go-mutesting` (Go). Install it only
   with the user's approval (see `AVOID.md`).

### R-3: Coverage is a scanning tool, not a target
A high global average hides weak modules.
- Review coverage **per file or module** and open a finding for files below the threshold.
- **Branch coverage:** high line coverage with low branch coverage means lines run but decisions and edge cases
  are not tested. Always look at branches.

### R-4: Every planned test needs a concrete counterpart (traceability)
Every test scenario promised in the plan, task list or specification must map to a real test function
(for example `tests/test_auth.py::test_token_expiry`).
- A scenario that exists only in the plan is not done; report it as a finding.
- A test deliberately deferred (missing external service, missing environment) is written in the report with its
  reason. It is never skipped silently.

### R-5: Test agents write tests; they do not silently change production code
- Adding tests, strengthening scenarios and repairing test infrastructure are allowed.
- If a finding requires a change to **business logic, an API contract or output**:
  - the test agent does not patch it alone;
  - it opens a blocker in `AGENT_QUESTIONS.md` addressed to the developer agent or the user, and the outcome is
    recorded in `DECISIONS.md`.

### R-6: A green suite does not mean there are no errors (stderr and log check)
- Exit code `0` and green tests are not enough.
- Scan **stderr, unhandled promise rejections, warnings and log output**.
- Separate the expected logs of deliberate negative tests from real, unexpected problems (connection leaks,
  deprecation warnings, null references).

### R-7: Test code is held to the same standard as production code (test hygiene)
Forbidden practices that make suites flaky or produce false positives:
- Fixed sleeps (`sleep(5)`, `Thread.sleep`). Use condition-based waiting (polling, awaitility) instead.
- Order dependence between tests. Every test must run on its own.
- Shared dirty state (global mutable state, databases or files that are not cleaned up).
- Fixed ports and fixed temporary paths (`/tmp/test.txt`). Use fixtures and temporary directories.
- Tests that only check for `200 OK` without validating the response body.

### R-8: Every finding is numbered and tracked until it is closed
- Findings go into `TEST_FINDINGS.md` as `T-001`, `T-002`, and so on. Numbers are never reused.
- The text of an existing finding is **never deleted or rewritten**; only its **Status** changes
  (`Open`, `Resolved`, `Awaiting user decision`, `Deferred: <phase>`).
- New findings are always appended at the bottom.

### R-9: Closing a phase or task requires independent verification
- A phase or critical feature cannot be marked Done until its quality criteria have been verified
  **independently**.
- **The agent that owns the phase or wrote the code cannot be its only approver.**
- A test agent or a separate reviewer agent performs the verification and records it in `AGENT_LOG.md`.
  In a single-agent setup, the user or a fresh session with no memory of writing the code acts as the reviewer.

### R-10: A new test is accepted because it passes inside the WHOLE suite, not alone
- A new test passing on its own (`pytest tests/test_new.py`) does not finish the work.
- Run the **entire suite** from start to finish.
- Reason: a test that looks clean in isolation can leave open files, global state or mock leftovers behind that
  break a later test (test pollution).

---

## 2. Review Report Template

Produce this report at the end of every review round or phase closing:

```markdown
### Review Summary: YYYY-MM-DD (<agent-id>)

| Test group | Command | Status | Coverage | Notes |
| :--- | :--- | :--- | :--- | :--- |
| Unit | `pytest tests/unit` | PASS (42/42) | 88% | Clean |
| Integration | `pytest tests/integration` | PASS (12/12) | 81% | DB cleanup verified |

- **Mutation-checked tests:** `test_payment_retry`, `test_auth_token_expiry` (both turned red as expected).
- **Background error check (stderr and logs):** No unexpected errors or leaks.
- **Findings opened or updated:** T-003 resolved, T-004 opened.
```
