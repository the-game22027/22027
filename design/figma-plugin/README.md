# Screen builder (Figma development plugin)

Builds the app screens in the design file from code. We use it because the Figma MCP tools on the Starter plan stop after about 20 calls a month; a plugin running in your Figma app has no such limit.

## Run it

1. Open the **Figma desktop app** (development plugins do not run in the browser) and the file *The Game — App Design*.
2. First time only: **Plugins → Development → Import plugin from manifest…** and pick `design/figma-plugin/manifest.json`.
3. **Plugins → Development → The Game — screen builder →** pick one:
   - **Build everything:** the shell and predictions (Flows 2–3), then the battle games (Flows 4–6).
   - **Build app shell & predictions:** Flows 2–3 only.
   - **Build battle games:** Flows 4–6 only (needs the shell built once: it reuses `Button / Secondary` and links into the arena). Rebuilding the shell later breaks the links from the games into the arena; run this again after it.

   It ends with a message: `✓ Built: …` or `✗ Stopped after …: <reason>`.
4. Send a screenshot (or the message) back to Claude.

Running it again is safe: each command deletes the sections and components it built before and builds them again. Shell: `Flow 2`, `Flow 3`, `Card / Match`, `Chip / Filter`, `Day / Pill`, `Button / Secondary`. Games: `Flow 4`, `Flow 5`, `Flow 6`, `Battle / Top bar`, `Battle / Answer bar`, `Grid / Cell`, `Background / Studio`, `Background / Tactics board`; it also adds the color variables `player/rival` and `player/on-rival` when they are missing. It never touches Flow 1 except to point its last buttons at the new home and remove the old home stub.

## What it needs in the file

Everything Flow 1 built: the color variables, the text styles, `Button / Primary`, `Nav / Tab bar` and `Background / Pitch at night`. It finds them by name, so renaming them breaks the build (the message says which one is missing).
