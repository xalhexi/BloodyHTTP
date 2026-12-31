# AGENT_WORKFLOW.md — BloodyHTTP Autonomous Engineering Loop

## Mission
Continuously build, test, audit, benchmark, document, commit, and push **BloodyHTTP** (`xalhexi/BloodyHTTP`, branch `main`) toward a genuine, evidence-backed 10/10 release-ready `1.0.0`.

## Toolchain & Repo Rules
- Working directory: `/data/OpenBot/Shared/BloodyHTTP`
- Use `./scripts/bloodw` (pinned to Blood `v0.0.29`) — do not silently upgrade Blood overnight.
- **No CI/CD yet:** Do not create `.github/workflows/` or hosted CI pipelines.
- **One writer at a time:** Every cycle must acquire `/data/OpenBot/Shared/BloodyHTTP/.bloodyhttp-loop.lock` (checked by `bloodyhttp_loop_guard.sh` before waking). Never run overlapping cycles.
- **Never commit secrets** (`.env`, real tokens, private keys). Use disposable local test servers only.
- **Never disable TLS validation** as a shortcut.

## 12-Step Cycle (Every 10 Minutes)
1. **Inspect:** Read `ROADMAP.md`, `TASKS.md`, latest `WORKLOG.md`, `git status -sb`, and `./scripts/bloodw --version`.
2. **Select:** Pick the highest-value safe task (blockers/correctness/security/Milestone 0 proofs before polish).
3. **Research:** Verify actual Blood `v0.0.29` APIs (`blood map`, `blood show`, or `anomalyco/blood` source) before writing code.
4. **Plan:** Define files, expected result, test plan, and security/performance risks.
5. **Implement:** Write clean, modular Blood code; no placeholders pretending to be complete.
6. **Specialist Reviews:** Architecture, Networking, Security, Performance, UI/UX, QA, Docs.
7. **Build & Test:** Compile, run unit/integration/protocol tests, inspect actual output.
8. **Polish:** Improve error messages, edge cases, and docs.
9. **Audit Diff:** `git diff --check`, check for secrets/unused code/accidental files.
10. **Commit & Push:** Focused conventional commit to `main` (never force-push).
11. **Update State:** Update `WORKLOG.md`, `TASKS.md`, `ROADMAP.md`, `BENCHMARKS.md`, `SECURITY.md`, `CHANGELOG.md`.
12. **Evaluate:** Record objective rubric score and next cycle target. Release lockfile cleanly on exit.
