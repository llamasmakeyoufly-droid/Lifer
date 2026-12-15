# antialgorithm skill

A Claude Code skill. When a creative choice is left open, such as a name, an idea, a visual style, a layout or a slogan, it makes Claude notice the first, most average answer and move away from it on purpose. Claude Code loads it when a task matches the description at the top of `SKILL.md`, and you can also ask for it by name.

- **Where it stops:** the skill says it is not for code, bug fixes or choices already made, and that standing rules always win over it. In this repository those choices are in `DESIGN.md` and `PRODUCT.md`: they still decide how Lifer looks and reads, and the skill only works on what they leave open.
- **What it runs:** `scripts/seed.py` rolls a random starting point and `scripts/moves.py` lists recent moves. Both use only the Python standard library and keep a short history in `~/.local/state/antialgorithm/history.jsonl`, outside the repository. `scripts/rough.py` makes the lines of an SVG look hand drawn. `scripts/check.py` renders an SVG to find text that is clipped, covered, faint or too small; it needs numpy, Pillow and either `rsvg-convert` or cairosvg. None of them uses the network.
- **Source:** `SKILL.md`, `visuals.md` and `scripts/` from [mankidev/antialgorithm](https://github.com/mankidev/antialgorithm) v1.1.0 (commit `8e00a8e`), unchanged, under the MIT licence in `LICENSE`. Its README, translations, images and plugin files are left out.
- **Updating:** read the newer files first, copy the same set over, and change the commit above.
- **Turning it off:** delete this folder.
