# Claude Skill Router

Keep [Claude Code](https://claude.com/claude-code)'s global skill footprint small, and load
project-relevant skills automatically instead of installing everything everywhere.

## The problem

Claude Code discovers skills from `~/.claude/skills/` (global, every project) and
`.claude/skills/` (project-local). Every skill sitting in `~/.claude/skills/` gets its
name + description listed in the system prompt on every turn of every session, whether
that project needs it or not. If you accumulate dozens or hundreds of skills across every
domain you've ever worked in, you pay for all of them, all the time.

## The idea

1. **Archive everything outside the global path.** Keep your full skill collection in a
   plain folder (`$HOME/claude-skills-archive` by default), organized into category
   subfolders, indexed by a flat `CATALOG.md` and a per-category `README.md`. None of
   this costs any tokens — it's just files on disk until something reads them.
2. **Install only what a project actually uses.** Two ways in:
   - **`agent-sort`** — reads your repo (package.json, lockfiles, framework configs,
     test setup, ...), matches the evidence against `CATALOG.md`, proposes a DAILY
     install list with a one-line reason per skill, and only copies files into
     `.claude/skills/` after you confirm.
   - **`configure-ecc`** — the same idea as an interactive wizard, for when you'd rather
     browse categories and pick manually instead of trusting automatic detection.
3. **Trigger it automatically on a new project.** A `SessionStart` hook checks whether
   `.claude/skills/` exists yet; if not, it tells Claude to run `agent-sort` as soon as
   you give your first task in that project.
4. **Add new skills without touching the router.** `skill-importer` takes a link, repo,
   or local file, classifies it into a category, copies it into the archive, and updates
   `CATALOG.md` + the category's `README.md` + `INDEX.md` in the same step — so
   `agent-sort`/`configure-ecc` see it on their very next read, with zero code changes.

## Layout

```
skills/
  agent-sort/SKILL.md        # automatic, evidence-based install proposal
  configure-ecc/SKILL.md     # interactive install wizard
  skill-importer/SKILL.md    # registers a new skill into the archive
hooks/
  skills-advisor-check.sh    # SessionStart hook: nudge agent-sort on a fresh project
settings.snippet.json        # hook registration to merge into ~/.claude/settings.json
archive-template/            # empty archive shape to copy to $HOME/claude-skills-archive
  INDEX.md
  CATALOG.md
  generic/README.md
```

This repo ships the **router mechanism**, not a pre-filled skill archive — `archive-template/`
is an empty skeleton. Bring your own skills (or use `skill-importer` to pull them in one
at a time) and the three tracking files will grow from there.

## Setup

1. Copy the three skills into `~/.claude/skills/` (or your project's `.claude/skills/`):
   ```bash
   cp -r skills/agent-sort skills/configure-ecc skills/skill-importer ~/.claude/skills/
   ```
2. Seed your archive from the template:
   ```bash
   cp -r archive-template "$HOME/claude-skills-archive"
   ```
   Set `SKILL_ARCHIVE` in your environment if you want it somewhere else — all three
   skills default to `$HOME/claude-skills-archive` but honor `SKILL_ARCHIVE` if set.
3. Wire up the automatic-detection hook:
   ```bash
   mkdir -p ~/.claude/hooks
   cp hooks/skills-advisor-check.sh ~/.claude/hooks/
   chmod +x ~/.claude/hooks/skills-advisor-check.sh
   ```
   Then merge `settings.snippet.json` into `~/.claude/settings.json` (under the
   top-level `"hooks"` key — merge, don't overwrite, if you already have hooks configured).
4. Restart Claude Code. Open a project with no `.claude/skills/` yet and give it a task —
   it should propose running `agent-sort` before doing anything else.

## Adding skills to your archive

Either drop them in by hand and update `CATALOG.md`/the category `README.md`/`INDEX.md`
yourself, or just tell Claude:

> install this skill: <link or path>

`skill-importer` handles fetching, classifying, copying, and registering it in all three
tracking files for you.

## Notes

- `agent-sort` always asks for confirmation before copying anything into
  `.claude/skills/` — it never installs silently.
- LIBRARY-bucketed skills (things `agent-sort` decided the repo doesn't need daily)
  aren't deleted — they just stay in the archive, reachable via `CATALOG.md` search.
- None of this replaces Claude Code's built-in skill-listing budget controls
  (`skillListingBudgetFraction`, `skillListingMaxDescChars` in `settings.json`) — it
  works alongside them by keeping the *count* of always-loaded skills small in the
  first place.

## License

MIT — see [LICENSE](LICENSE).
