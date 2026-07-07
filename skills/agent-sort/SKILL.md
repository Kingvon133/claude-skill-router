---
name: agent-sort
description: Build an evidence-backed install plan for a specific repo by sorting skills into DAILY vs LIBRARY buckets using parallel repo-aware review passes. Use when your skill set should be trimmed to what a project actually needs instead of loading everything every session.
---

# Agent Sort

Use this skill when a repo needs a project-specific skill surface instead of a full/global install.

The goal is not to guess what "feels useful." The goal is to classify candidate skills with evidence from the actual codebase.

## When to Use

- A project only needs a subset of your skill archive and full installs are too noisy
- The repo stack is clear, but nobody wants to hand-curate skills one by one
- You want a repeatable install decision backed by grep evidence instead of opinion
- You need to separate always-loaded daily surfaces from searchable library/reference surfaces
- A repo has drifted into the wrong skill set and needs cleanup

## Source of candidate skills

Candidates come from a local skill archive, not a remote clone:

```
ARCHIVE="${SKILL_ARCHIVE:-$HOME/claude-skills-archive}"
```

Set `SKILL_ARCHIVE` if your archive lives somewhere other than the default. Read `$ARCHIVE/CATALOG.md` (every skill: name | category | description) as the full candidate pool before classifying anything. Do not assume a specific subset — cover every category present in the archive.

## Non-Negotiable Rules

- Use the current repository as the source of truth, not generic preferences
- Every DAILY decision must cite concrete repo evidence
- LIBRARY does not mean "delete"; it means "keep accessible without loading by default"
- Do not install hooks, rules, or scripts that the current repo cannot use
- Prefer this install system over introducing a second one

## Outputs

Produce these artifacts in order:

1. DAILY inventory
2. LIBRARY inventory
3. install plan
4. verification report
5. optional `skill-library` router if the project wants one

## Classification Model

Use two buckets only:

- `DAILY`
  - should load every session for this repo
  - strongly matched to the repo's language, framework, workflow, or operator surface
- `LIBRARY`
  - useful to retain, but not worth loading by default
  - should remain reachable through search, router skill, or selective manual use

## Evidence Sources

Use repo-local evidence before making any classification:

- file extensions
- package managers and lockfiles
- framework configs
- CI and hook configs
- build/test scripts
- imports and dependency manifests
- repo docs that explicitly describe the stack

Useful commands include:

```bash
rg --files
rg -n "typescript|react|next|supabase|django|spring|flutter|swift"
cat package.json
cat pyproject.toml
cat Cargo.toml
cat pubspec.yaml
cat go.mod
```

## Parallel Review Passes

If parallel subagents are available, split the review into these passes:

1. Agents — classify `agents/*`
2. Skills — classify `skills/*`
3. Commands — classify `commands/*`
4. Rules — classify `rules/*`
5. Hooks and scripts — classify hook surfaces, MCP health checks, helper scripts, OS compatibility
6. Extras — classify contexts, examples, MCP configs, templates, guidance docs

If subagents are not available, run the same passes sequentially.

## Core Workflow

### 1. Read the repo

Establish the real stack before classifying anything:

- languages in use
- frameworks in use
- primary package manager
- test stack
- lint/format stack
- deployment/runtime surface
- operator integrations already present

### 2. Build the evidence table

For every candidate surface, record:

- component path
- component type
- proposed bucket
- repo evidence
- short justification

Use this format:

```text
frontend/react-patterns   | skill | DAILY   | 84 .tsx files, next.config.ts present  | core frontend stack
backend/django-patterns   | skill | LIBRARY | no .py files, no pyproject.toml        | not active in this repo
testing/react-testing     | skill | DAILY   | vitest.config.ts + *.test.tsx present  | active test stack
mobile/dart-flutter-patterns | skill | LIBRARY | no pubspec.yaml                    | not this repo's stack
```

Component path = `<archive-category>/<skill-name>` from CATALOG.md, not a repo-internal path.

### 3. Decide DAILY vs LIBRARY

Promote to `DAILY` when:

- the repo clearly uses the matching stack
- the component is general enough to help every session
- the repo already depends on the corresponding runtime or workflow

Demote to `LIBRARY` when:

- the component is off-stack
- the repo might need it later, but not every day
- it adds context overhead without immediate relevance

### 4. Build the install plan (no execution yet)

Translate the classification into a proposed action — DO NOT run any `cp` yet:

- DAILY skills -> would run `mkdir -p .claude/skills && cp -r "$ARCHIVE/<category>/<skill>" .claude/skills/`
- LIBRARY surfaces -> stay in the archive, reachable via CATALOG.md search or `skill-library`

If the repo already uses selective installs, propose updating that plan instead of creating another system.

**HARD GATE — confirm before installing.** List every DAILY skill by name with a one-line reason (the repo evidence that promoted it), then ask for confirmation (e.g. "Install all listed" / "Let me adjust the list" / "Cancel"). Do NOT run any `cp -r` into `.claude/skills/` until the user confirms. If they want to adjust, update the list and ask again.

Only after explicit confirmation:
1. Run the `mkdir -p` / `cp -r` commands for the confirmed skills
2. Remind the user: installed skills only load in a new session — restart to activate

### 5. Create the optional library router

If the project wants a searchable library surface, create:

- `.claude/skills/skill-library/SKILL.md`

That router should contain:

- a short explanation of DAILY vs LIBRARY
- grouped trigger keywords
- where the library references live

Do not duplicate every skill body inside the router.

### 6. Verify the result

After the plan is applied, verify:

- every DAILY file exists where expected
- stale language rules were not left active
- incompatible hooks were not installed
- the resulting install actually matches the repo stack

Return a compact report with:

- DAILY count
- LIBRARY count
- removed stale surfaces
- open questions

## Handoffs

If the next step is interactive installation or repair, hand off to `configure-ecc`.

## Output Format

Return the result in this order:

```text
STACK
- language/framework/runtime summary

DAILY
- always-loaded items with evidence

LIBRARY
- searchable/reference items with evidence

INSTALL PLAN
- what should be installed, removed, or routed

VERIFICATION
- checks run and remaining gaps
```
