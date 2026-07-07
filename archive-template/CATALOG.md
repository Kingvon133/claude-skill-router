# Skill Catalog

Flat list, one line per skill, format:

```
- **<skill-name>** | <category> | <one-line description>
```

`agent-sort` and `configure-ecc` read this file fresh on every run — this is the single
source of truth for "what skills exist and what do they do." Keep it in sync whenever
you add, remove, or rename a skill (the `skill-importer` skill does this automatically
when you ask Claude to import a new skill).

<!-- Example entries — replace with your own:
- **react-patterns** | frontend | React component structure, hooks, state management, and performance patterns
- **django-security** | backend | Django auth, CSRF, SQL injection, and XSS prevention checklist
-->
