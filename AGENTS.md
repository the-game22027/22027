# AGENTS.md

For any coding agent working in this repository (Claude Code, Cursor, Codex, Gemini, Antigravity, …).

## 1. Read first

1. [CLAUDE.md](CLAUDE.md): the project, the hard constraints, the architecture rules and the commands. Everything there applies to you, whatever tool you are.
2. The docs your task names (index: [docs/README.md](docs/README.md)).

## 2. The app's design: one canvas

**Every screen of the app is designed on one design canvas, and the app follows it** (product owner, 2026-11-27).

- **The canvas:** <https://claude.ai/artifact/8FEMWMkapvsvYy44orw8HD> ("The Game — screen preview"). The product owner reviews and approves screens there. It is private: you may not be able to open it.
- **Its copy in git:** [design/preview/project/](design/preview/project/). This is what you read. One `.dc.html` file per artboard (a phone screen of 390 × 844, taller when it scrolls, or a component), and [canvas.json](design/preview/project/canvas.json) as the index: each artboard's `title`, `page` and position, and the notes that explain each flow.
- **The design rules:** [docs/design/README.md](docs/design/README.md) (direction, tokens, worlds, navigation) and [design/preview/README.md](design/preview/README.md) (the file format and how the copy is kept in sync).

The Figma file and `design/figma-plugin/` are older copies. When they disagree with the canvas, the canvas wins.

## 3. Building a screen in the app (Flutter, `apps/mobile`)

1. **Find its artboard.** Search `canvas.json` for the screen's `title`, then open the `.dc.html` file. The app's flows are on the page `app` (التطبيق), the screens every battle shares on `match`, and each game on its own page.
2. **Build only what is drawn.** No screen without an artboard. If the design misses a state or a screen, stop and say so; do not invent one.
3. **Match it:**
   - copy, order, colours, sizes and spacing;
   - every state the artboard shows (its `data-props` options and the `renderVals()` branches are the states);
   - right to left, with Western digits.
4. **Reuse.** A component artboard (for example `BattleBar`, `AnswerBar`, `MatchCard`, `Nav`, `ScreenHeader`, `Pitch`, `Studio`) becomes one Flutter widget with the same name, used everywhere the artboards `<dc-import>` it. Game worlds already have an engine in `lib/core/design/worlds/`.
5. **Copy goes to the ARB files** (Arabic from the artboard, English to match). Never hard-code text.
6. **Numbers in artboards are samples.** Points, ranks, names and counts are placeholders (DEC-01 and others are open). The app shows what the server sends.
7. **The server decides** (CLAUDE.md §2.6). An artboard that shows a result shows what the server sent; the app never computes it.
8. **Architecture still applies:** clean architecture per feature, files of 200 lines at most, and golden tests for widgets (CLAUDE.md §5, ADR-0028).

## 3b. Who builds which screens

[docs/design/screens-plan.md](docs/design/screens-plan.md): the three agents, their branches and folders, the phases, and the rules that keep their work from conflicting.

## 4. Changing the design

- Only when your task is a design task. A coding task never edits `design/preview/`.
- Edit the files in `design/preview/project/` and follow the rules in [design/preview/README.md](design/preview/README.md).
- Only a Claude Code session can publish to the canvas. Say in your summary which artboards you changed, so the product owner can have them published and reviewed.

## 5. Working rules

- Git, commits and PRs: CLAUDE.md §5. Never commit to `main`, never push or merge unless the product owner asks.
- Prompts written for agents (`docs/prompts/`) stay local: never commit them.
- Report what you ran and its exit code. A run is green only when it exits 0.
- **No Claude subagents (product owner, 2026-12-11):** when subagents or parallel workers are used, none of them may run on Claude (no `Agent` tool, no `.claude/agents/` roles, no Claude provider), so the quota is not burned. Only OpenCode workers via `delegate_task` are allowed (next bullet). No OpenCode worker available: work in the main session; never fall back to a Claude subagent.
- **Quota-saving offload (T3 Code):** reserve Claude and Antigravity for planning, architecture, core builds, tricky bugs, Egyptian Arabic copy, and final review. Offload well-scoped mechanical tasks (tests, splitting >200-line Dart files, lint/analyze fixes, boilerplate, `data/` scripts, `learn/` drafts) via `delegate_task` to OpenCode (`opencode/deepseek-v4.1-flash-free` primary; active Colab GPU model secondary only after `scripts/check-opencode-workers.sh` shows `ONLINE`). Follow the `offload-worker` skill (`.agents/skills/offload-worker/SKILL.md` / `.claude/skills/offload-worker/SKILL.md`) and always review the diff before accepting.
- **CI runner:** CI runs on GitHub-hosted runners by default. When the hosted minutes run out (jobs fail at once, before any step), the product owner switches CI to their **self-hosted runner** with the repository variable `CI_RUNNER`: `gh variable set CI_RUNNER --body self-hosted`; back with `gh variable delete CI_RUNNER`. Every workflow reads it as `runs-on: ${{ vars.CI_RUNNER || 'ubuntu-latest' }}` and also accepts `workflow_dispatch` (`gh workflow run <file>`). Check the variable (`gh variable list`) before you diagnose a red or stuck check. While it is `self-hosted`, the runner is started by hand (`cd ~/actions-runner && ./run.sh`), so a job can sit **Queued** until the owner starts it (GitHub drops a job queued for 24 hours): that is not a failure and not a reason to change a workflow; report it and ask the owner to start the runner. Never install the runner as a boot service, and never put secrets or untrusted fork code on it. Backend integration tests and the data job need Docker running on that machine.
