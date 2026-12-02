# ADR-0030: The mobile UI foundation: tokens, core components, one shell

- **Status:** Accepted
- **Date:** 2026-11-27
- **Related:** ADR-0028 (clean architecture); `docs/design/README.md`; `docs/design/screens-plan.md`; `AGENTS.md`

## Context
The screens are about to be built by three agents at once (screens-plan), from the design canvas. Until now the app used plain Material 3 with a green seed colour. Without a shared base, each agent would copy hex values and paddings from the artboards, the same button would exist three times, and every agent would edit the router and the theme, the files where branches conflict.

## Decision
- **Four layers, each using only the ones below it:**
  1. **Tokens** (`lib/core/design/`): `NightMatchColors`, `MatchSpacing`, `MatchRadius`, `MatchSizes` as constants, and `MatchTypography` (Lalezar, Readex Pro, Oswald) as a theme extension read with `context.matchText`.
  2. **Core components** (`lib/core/design/components/`): one widget per component artboard, with its name: `AccentButton`, `SecondaryButton`, `DangerButton`, `SolidCard`, `Pill`, `PlayerAvatar`, `ScreenHeader`, `SegmentedTabs`, `MatchSwitch`, `CodeCells`, `MatchNavBar`, `OfflineBanner`, `LoadingCards`, `ErrorCard`, `EmptyState`. They take plain values and callbacks: no Riverpod, no domain models, no copy of their own.
  3. **Feature widgets** (`<feature>/presentation/widgets/`): what only one feature uses. A widget a second feature needs moves to layer 2.
  4. **Screens** (`<feature>/presentation/views/`): read one view model and switch over its state; every state the artboard draws.
- **Colours and spacing are constants; text styles are a theme extension.** The app has one dark look, so a colour lookup through the theme would buy nothing. Text styles go through the theme so the accessibility text scale and the locale reach them.
- **The fonts ship with the app** (static weights cut from the Google Fonts variable files, OFL), so the first screen never waits for the network. Tests load them, so goldens show the real type.
- **One shell:** a `StatefulShellRoute` with four tabs (matches, ranking, squad, account), each keeping its own stack, under `MatchNavBar`. The center العب button pushes the arena (`/play`) over the shell, full screen.
- **Each feature owns a routes file** (`<feature>_routes.dart`); `lib/app/router.dart` only puts the lists together. Agents never edit the router.
- **A test enforces layer 1:** no `Color(0x…)`, `Colors.*` (except `transparent`) or `fontFamily:` outside `lib/core/design/` and the theme.

## Alternatives considered
- **Material's `ColorScheme` and `TextTheme` names** (`primary`, `headlineSmall`): the artboards' names (`amber`, `muted`, `headline`) would be translated on every screen, and stock widgets would still need overrides. Kept only for stock widgets (fields, dialogs).
- **A widget catalog package (Widgetbook):** another dependency and app to keep; golden tests already picture every component state.
- **`google_fonts` at runtime:** needs the network on first launch; bundling costs about 1 MB.

## Consequences
+ Agents build screens from the same parts; a token or component change reaches every screen.
+ Three branches touch disjoint files: the router, the theme and the shared parts change only in the orchestrator's branch.
− Icons are Material icons for now; the artboards' custom icons (the shirt, the ball) become an icon set later.
− A component missing from layer 2 is first built inside a feature and moved later, so for a while it may exist twice.
