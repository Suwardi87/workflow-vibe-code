---
name: scaffold
description: Scaffold a new project from a template stack. Use when user runs /scaffold or says "scaffold", "create project", "new project", "init project". Delegates to scripts/init-project.sh which copies templates, wizard, config, scripts, docs, and sets up githooks.
---

# Scaffold Project

## Stacks
- `nextjs` — Next.js + TypeScript + Tailwind
- `vue-nuxt` — Vue 3 + Nuxt + TypeScript + Tailwind
- `node-api` — Node.js + Express + TypeScript
- `python` — Python + FastAPI/Django
- `mobile-expo` — React Native + Expo + TypeScript
- `flutter` — Flutter + Dart (Feature-First)
- `go` — Go + Clean Architecture

## Steps

Do NOT scaffold manually. Always delegate to `scripts/init-project.sh`:

```bash
bash scripts/init-project.sh <stack> <project-name>
```

The script handles:
1. Stack-specific scaffold (create-next-app, nuxi, flutter create, manual mkdir, etc.)
2. Copy `_common/` boilerplate (TODO.md, pre-push hook)
3. Copy stack-specific overrides (AGENTS.md, stack.env, ci.yml, githooks, docker-compose, etc.)
4. Copy workflow wizard (`workflow-vibe-code.sh`) + config
5. Copy docs (WORKFLOW.md, TUTORIAL.md, STYLE_GUIDE.md, ROADMAP.md)
6. Copy helper scripts (read-config, list-stacks, collect-test-result, generate reports, backup, setup_runner)
7. Setup .gitignore with `/reports/`
8. Create `opencode.json` with instructions pointing to all docs
9. Git init + initial commit + activate githooks

## After Scaffold

Tell the user to:
- `cd <name>`
- Edit `config.env` for branding/project-specific settings
- Start the dev server
- Describe their first feature to begin vibe coding
