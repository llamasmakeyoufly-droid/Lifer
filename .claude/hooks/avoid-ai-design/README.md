# avoid-ai-design check

After Claude Code edits or writes a file, `.claude/settings.json` runs `detect.mjs` on it. When the file has a serious AI-design tell (P0 or P1), Claude is shown the list and can fix it in the same turn. Otherwise the check is silent.

- **What it reads:** web files only (HTML, CSS, JS, TS, Vue, Svelte, Astro, MDX). Dart is not checked, so in this repository it mostly covers mockups and other web pages.
- **What it does:** reads the edited file and prints findings. It makes no network calls and changes no files. It needs Node 18 or later, and is skipped when Node is missing.
- **Source:** `scripts/detect.mjs` from [funboy322/avoid-ai-design](https://github.com/funboy322/avoid-ai-design) v0.6.0 (commit `2cac812`), unchanged, under the MIT licence in `LICENSE`.
- **Keeping a deliberate choice:** put `avoid-ai-design-ignore: <ID>` on or above the line.
- **Turning it off:** remove the `PostToolUse` entry from `.claude/settings.json`, or use `/hooks` in Claude Code.
