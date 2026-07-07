---
name: configure-ecc
description: Interactive installer that guides users through selecting and installing skills from a local skill archive into user-level or project-level directories, verifies paths, and optionally optimizes installed files.
---

# Configure Skill Router

An interactive, step-by-step installation wizard for a local skill archive. Uses `AskUserQuestion` to guide users through selective installation of skills, then verifies correctness and offers optimization.

## When to Activate

- User says "configure skills", "install skills", "setup skill archive", or similar
- User wants to selectively install skills from the archive
- User wants to verify or fix an existing installation
- User wants to optimize installed skills for their project

## Prerequisites

Copy this skill to `~/.claude/skills/configure-ecc/SKILL.md` (or your project's `.claude/skills/`), then activate by saying "configure skills".

---

## Step 0: Use the local skill archive

The source of truth is a local archive directory:

```
ARCHIVE="${SKILL_ARCHIVE:-$HOME/claude-skills-archive}"
```

It holds skills organized into category folders (see `archive-template/` in this repo for the expected shape: `INDEX.md`, `CATALOG.md`, and one folder per category with its own `README.md`). `$ARCHIVE/CATALOG.md` lists every skill as `name | category | description` — read it fresh each time instead of relying on any hardcoded list.

If `$ARCHIVE` doesn't exist, stop and tell the user — do not fall back to cloning something from the internet on their behalf.

---

## Step 1: Choose Installation Level

Use `AskUserQuestion` to ask the user where to install:

```
Question: "Where should skills be installed?"
Options:
  - "User-level (~/.claude/)" — "Applies to all your Claude Code projects"
  - "Project-level (.claude/)" — "Applies only to the current project"
  - "Both" — "Common/shared items user-level, project-specific items project-level"
```

Store the choice as `INSTALL_LEVEL`. Set the target directory:
- User-level: `TARGET=~/.claude`
- Project-level: `TARGET=.claude` (relative to current project root)
- Both: `TARGET_USER=~/.claude`, `TARGET_PROJECT=.claude`

Create the target directories if they don't exist:
```bash
mkdir -p $TARGET/skills
```

---

## Step 2: Select & Install Skills

### 2a: Choose Scope

Ask whether the user wants a small always-on core or a broader install:

```
Question: "Install a minimal core, or include niche/domain packs?"
Options:
  - "Minimal core (recommended)" — "Just the general workflow skills you already keep global"
  - "Core + selected niche" — "Add domain-specific skills from the archive after core"
  - "Niche only" — "Skip core, install specific domain skills"
```

### 2b: Choose Skill Categories

Read `$ARCHIVE/CATALOG.md` and `$ARCHIVE/INDEX.md` fresh — never use a hardcoded category list, since the archive's contents are user-specific and change over time. Present the **actual current categories and counts** from `INDEX.md` via `AskUserQuestion` with `multiSelect: true`.

### 2c: Confirm Individual Skills

For each selected category, grep that category's block out of `CATALOG.md` (or read the category's own `README.md`) and print the full list of skill names + descriptions found there. Ask the user to confirm or deselect specific ones. If the list is long, print it as text and offer "Install all listed" plus a free-text option for the user to name specific skills.

### 2d: Execute Installation

For each selected skill, copy the entire skill directory from its category folder in the archive:

```bash
mkdir -p "$TARGET/skills"
cp -R "$ARCHIVE/<category>/<skill-name>" "$TARGET/skills/"
```

If a candidate in the archive is itself a plugin (a folder with its own `.claude-plugin/plugin.json` bundling several skills under a nested `skills/` folder), copy its individual subfolders instead of the container folder — check for this before copying.

When iterating over globbed source directories, never pass a trailing-slash source directly to `cp`. Use the directory path as the destination name explicitly:

```bash
cp -R "${src%/}" "$TARGET/skills/$(basename "${src%/}")"
```

If a skill folder contains more than `SKILL.md` (config files, hooks, scripts), copy the whole directory, not just the markdown file.

---

## Step 3: Post-Installation Verification

### 3a: Verify File Existence

```bash
ls -la $TARGET/skills/
```

### 3b: Check Path References

Scan installed `.md` files for path references that assume a different install level:

```bash
grep -rn "~/.claude/" $TARGET/skills/
```

For project-level installs, flag any skill that references `~/.claude/skills/` by name — check the referenced skill was also installed, or that the reference is expected to resolve at user level (e.g. shared config directories).

### 3c: Report Issues

For each issue found, report:
1. **File**: the file containing the problematic reference
2. **Line**: the line number
3. **Issue**: what's wrong
4. **Suggested fix**: what to do about it

---

## Step 4: Optimize Installed Files (Optional)

Use `AskUserQuestion`:

```
Question: "Would you like to optimize the installed files for your project?"
Options:
  - "Optimize skills" — "Remove irrelevant sections, adjust paths, tailor to your tech stack"
  - "Skip" — "Keep everything as-is"
```

If optimizing:
1. Read each installed `SKILL.md`
2. Ask the user what their project's tech stack is (if not already known)
3. Suggest removals of irrelevant sections
4. Edit the files in-place at the installation target (NOT the source archive)

**Critical**: only modify files in the installation target (`$TARGET/`), never modify files in `$ARCHIVE/`.

---

## Step 5: Installation Summary

Print a summary report:

```
## Installation Complete

### Installation Target
- Level: [user-level / project-level / both]
- Path: [target path]

### Skills Installed ([count])
- skill-1, skill-2, skill-3, ...

### Verification Results
- [count] issues found, [count] fixed

### Optimizations Applied
- [list changes made, or "None"]
```

Remind the user: installed skills only load in a new Claude Code session — restart to activate.

---

## Troubleshooting

### "Skills not being picked up by Claude Code"
- Verify the skill directory contains a `SKILL.md` file directly inside it (not nested deeper)
- For user-level: check `~/.claude/skills/<skill-name>/SKILL.md` exists
- For project-level: check `.claude/skills/<skill-name>/SKILL.md` exists

### "Path reference errors after project-level install"
- Some skills assume `~/.claude/` paths. Run Step 3 verification to find and fix these.
