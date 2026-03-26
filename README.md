# AgentSkills Spec

An open specification for packaging procedural knowledge for AI agents.

## The Problem

AI agents need procedural knowledge that no foundation model possesses: how to deploy *your* server, how to debug *your* infrastructure, how to follow *your* team's conventions. Today, this knowledge lives in massive system prompts, scattered documentation, or nowhere at all.

**AgentSkills** defines a standard format for packaging this knowledge into modular, reusable units that agents load on demand.

## Why Not Just System Prompts?

System prompts don't scale. A 10,000-token prompt with every procedure your agent might need wastes context on irrelevant instructions 95% of the time. Skills are loaded when relevant and discarded when done, keeping the context window focused.

Skills are also **portable**: a well-written skill works across different agent frameworks because it's just structured Markdown with optional scripts.

## Specification

### Directory Structure

```
skill-name/
├── SKILL.md              # Required: instructions and metadata
├── scripts/              # Optional: executable code (bash, python, etc.)
├── references/           # Optional: documentation loaded into context as needed
└── assets/               # Optional: templates, configs, static files
```

### SKILL.md Format

Every skill has a `SKILL.md` file with YAML frontmatter and Markdown instructions:

```markdown
---
name: deploy-staging
description: Deploy application to staging environment. Use when deploying new releases, hotfixes, or configuration changes to the staging server.
---

# Deploy to Staging

## Prerequisites
- SSH access to staging.example.com
- Docker and docker-compose installed
- Current branch pushed to origin

## Steps

1. SSH into staging server
2. Pull latest changes: `git pull origin main`
3. Build containers: `docker compose build`
4. Run migrations: `docker compose exec app python manage.py migrate`
5. Restart services: `docker compose up -d`
6. Verify health: `curl -s https://staging.example.com/health`

## Rollback

If deployment fails:
1. `docker compose down`
2. `git checkout <previous-tag>`
3. `docker compose up -d`
```

### Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Unique identifier (kebab-case) |
| `description` | Yes | When to use this skill. Include trigger words/phrases. |

The `description` field is critical: it's what the agent (or framework) uses to decide whether to load this skill. Write it as a clear "use when..." statement.

### Instruction Principles

1. **Concise over verbose.** The agent is already smart. Only include knowledge it can't infer.
2. **Procedures over explanations.** "Run X" beats "X is a tool that does Y, which is important because Z, so you should run X."
3. **Match freedom to fragility.** Narrow procedures for fragile operations. General guidance for flexible tasks.
4. **Include failure modes.** What breaks? What does the error look like? What's the fix?

### Scripts

Scripts in `scripts/` are executable code the agent can run directly:

```bash
#!/usr/bin/env bash
# scripts/deploy.sh — automated deployment
set -euo pipefail
# ...
```

Reference them from SKILL.md:
```markdown
Run `scripts/deploy.sh <environment>` to deploy.
```

### References

Files in `references/` are documentation the agent reads into context when needed. Use for API schemas, configuration examples, or domain knowledge too large for SKILL.md itself.

```markdown
For the full API schema, read `references/api-schema.md`.
```

## Design Guidelines

### Writing Good Descriptions

The description determines when a skill gets loaded. Bad descriptions cause missed activations or false matches.

**Good:**
```yaml
description: >
  Fix Laravel log permission errors on Castl workstations. Use when seeing
  "Permission denied" errors for laravel.log, or after deployments that
  change file ownership. Triggers on: laravel, log permissions, www-data,
  storage/logs.
```

**Bad:**
```yaml
description: Handles Laravel issues.
```

### Setting Degrees of Freedom

**Low freedom** (fragile operations):
```markdown
Run exactly: `chown -R www-data:www-data /var/www/storage/logs/`
Then: `systemctl restart php8.2-fpm`
```

**High freedom** (flexible tasks):
```markdown
Investigate the failing service. Check logs, resource usage, and recent
changes. Fix the root cause, not just the symptom.
```

### Skill Size

A skill should be **one concern**. If your SKILL.md covers both deployment and monitoring, split it into two skills. The agent loads what it needs.

Target: under 2,000 tokens for the SKILL.md content. Use `references/` for anything larger.

## Examples

This repository includes example skills in `examples/`:

| Skill | Description | Complexity |
|-------|-------------|------------|
| `fix-log-permissions` | Fix file ownership after deployment | Simple (script-driven) |
| `debug-docker-service` | Diagnose and fix Docker container issues | Medium (guided procedure) |
| `pr-review` | Review pull requests with quality criteria | Medium (high freedom) |
| `infrastructure-check` | Multi-step infrastructure health assessment | Complex (script + interpretation) |
| `api-integration` | Integrate with a third-party API | Complex (references + scripts) |

## Integration

AgentSkills is framework-agnostic. Any system that can:
1. Match a task description to a skill description
2. Read a Markdown file into context
3. Execute shell scripts

...can use AgentSkills.

Known compatible frameworks:
- [OpenClaw](https://github.com/openclaw/openclaw) (native support)
- Any LLM agent with file access and tool use

## Contributing

This is a living spec. If you're using skills in production, your experience improves the standard.

1. Fork this repo
2. Add examples, suggest spec changes, or report issues
3. Open a PR with a clear description of what you're changing and why

## License

MIT

## Origin

This specification emerged from running 9 AI agents in daily production since February 2026. The skill system evolved through practical use: fixing servers, reviewing code, managing infrastructure, and conducting research. Every design decision was earned through real failures.

Read more: [Running 9 AI Agents in Production](https://wanderclan.eu) by Vítor Andrade.
