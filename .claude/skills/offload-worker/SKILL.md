---
name: offload-worker
description: Offload well-scoped, mechanical coding tasks (unit/widget tests, splitting >200-line Dart files, lint/analyze fixes, boilerplate, data scripts, learn-card/PR drafts) to free/Colab OpenCode models (opencode/deepseek-v4.1-flash-free primary, active Colab GPU model secondary) via T3 Code delegate_task so Claude and Antigravity quota stays reserved for planning, architecture, complex builds, and review.
---

# Offload mechanical work to OpenCode workers

Reserve **Claude** and **Antigravity** for planning, architecture, contracts, core builds, tricky multi-layer bugs, creative Egyptian Arabic copy, and final code review. Delegate routine, well-bounded tasks to the free/Colab OpenCode workers.

## 1. Decide: offload or keep?

### Offload (GOOD fit)
- **Tests:** unit tests (`apps/backend`), widget/provider/golden tests (`apps/mobile`), `pytest` tests (`data/`), given the target file + 1 reference test.
- **Mechanical refactoring:** splitting Dart files over the 200-line cap (`file_length_test.dart`), renaming functions to clear `verb + object` names (`CLAUDE.md` §5), fixing `flutter analyze`, `eslint`, or `ruff` warnings.
- **Pattern-following boilerplate:** Freezed models, DTOs with `class-validator`, API↔domain mappers, ARB entries (given exact Arabic copy), routine `kb/` templates or CSV audit scripts in `data/`.
- **Small UI widgets:** building a simple widget/component when the `.dc.html` artboard and a reference component already exist.
- **Drafts:** `learn/` concept cards (~30 lines) and PR descriptions summarized from `git diff`.

### Keep on Claude / Antigravity (DO NOT offload)
- Architecture, module boundaries, DB schema/migrations, Prisma transactions + transactional outbox, WebSocket battle engine and concurrency/race conditions.
- Multi-layer debugging across Flutter + WebSockets + NestJS + Postgres.
- Designing new screens/artboards or writing creative Egyptian Arabic UI/question copy.
- Final diff review, verification of architecture tests, and git commits.

## 2. Select the worker (inside T3 Code)

1. Call `orchestrator_capabilities` once per thread and find an enabled provider with `driverKind: "opencode"` and `canRunChildTask: true` (currently `deepseek_colab`).
2. **Worker priority:**
   - **Primary (default, always on, 200k context):** `opencode/deepseek-v4.1-flash-free`.
   - **Secondary (fallback on rate limit, or parallel batch work):** the active Colab GPU model (e.g. `qwen2.5-coder:32b` or `qwen3-coder:30b`). **Always run `scripts/check-opencode-workers.sh` first** (3 s timeout) and delegate to Colab **only** if it prints `secondary (colab): ONLINE`.
3. Delegate with T3 Code's `delegate_task`:
   - `target`: `{ "providerInstanceId": "<enabled opencode instance>", "model": "<chosen model id>" }`
   - `role`: `"implementation"` or `"test"` (or `"research"` for read-only summaries)
   - `isolation`: `"shared"` when files are disjoint from other active work; `"worktree"` when running parallel edits that could overlap.
4. If the primary worker errors (expired key or rate limit) and Colab is offline, report the status clearly instead of silently burning expensive quota on a large mechanical batch.

## 3. Write a tight brief (critical for smaller/free models)

Smaller models succeed when scope is narrow and explicit. Include ONLY:
1. **Goal** (2–4 sentences).
2. **Exact files allowed** to read/edit (typically 1–4 files; never dump the whole `docs/` folder).
3. **One reference file** in the repo whose style/pattern to copy.
4. **Only the rules that apply here** (e.g. `<= 200 lines per Dart file`, no raw colours/fonts outside `lib/core/design/`, clear `verb + object` function names, no `any`).
5. **Exact verification commands** to run and report exit codes (`npm test -- <file>`, `fvm flutter analyze && fvm flutter test <file>`, `.venv/bin/ruff check .`).
6. **Non-goals:** do not commit, push, switch branches, or edit `CLAUDE.md`, `AGENTS.md`, `docs/architecture/`, or unrelated files.

## 4. Mandatory Review Gate

When `delegate_task` finishes:
1. Inspect `git diff` yourself (never trust the summary blindly).
2. Confirm architecture rules (file length <= 200 lines in Dart, clean imports, no raw design tokens, clear function names) and that verification commands exited `0`.
3. Fix small review findings (a few lines) directly yourself — do not launch another delegate for trivial fixes.
4. Commit only from the orchestrator when requested/ready (Conventional Commits, never on `main`).
