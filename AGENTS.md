# Vibe Coding Workflow

## Philosophy
- Human provides vision and direction. AI implements.
- Start small, ship fast, iterate. Never ask AI to "plan everything upfront."
- Treat AI output as a draft — review, test, refine in tight loops.

> **Catatan per-stack:** Untuk stack mobile (Flutter/Expo), alur kerja yang lebih ketat dengan 2x plan review tersedia di `templates/<stack>/WORKFLOW.md`. Opsional — pakai kalau team butuh disiplin plan-then-execute yang lebih dari default.

## Workflow Stages

### 1. Describe (Human)
Write what you want in plain language. Be specific about:
- What it does (user-visible behavior)
- Constraints (tech stack, libraries, APIs)
- Non-goals (what NOT to build)

### 2. Scaffold (Agent)
Use `/scaffold` command to set up project structure from template.
Then describe features one at a time — never batch unrelated features.

### 3. Implement (Agent)
For each feature:
1. Describe the feature clearly
2. Let agent implement
3. Run lint + typecheck
4. Run tests
5. Review the diff — say what to fix or approve
6. Move to next feature

### 4. Verify (Human + Agent)
After each feature is done:
- Run full test suite
- Manual smoke test if applicable
- Ask agent: "anything that looks wrong or incomplete?"

### 5. Refine (Loop)
Describe improvements. AI fixes. Repeat.

## Rules

- **One feature per prompt.** Mixing features creates confused output.
- **Test before ask.** Run tests yourself. Only report real failures.
- **Be terse.** Long prompts waste tokens and confuse direction.
- **Commit-First Workflow.** Always run `./workflow-vibe-code.sh` to stage, commit, and verify code locally before pushing to production. Refer to [WORKFLOW.md](file:///home/vue/devstack/www/workflow-vibe-code/WORKFLOW.md) for full details.
- **Never say "just do it."** Even simple tasks benefit from 1-line context.

## Commands

| Command | Use when |
|---------|----------|
| `/scaffold <stack>` | Start a new project (nextjs, vue-nuxt, node-api, python, mobile-expo) |
| `/review` | Ask agent to review recent changes |
| `/fix <issue>` | Describe a bug, agent investigates and fixes |
| `/refactor <target>` | Refactor specific file/module |
| `/test <what>` | Generate or improve tests for specific code |

## Safe Pipeline & Deployment
All scaffolded projects include a local pipeline script `./workflow-vibe-code.sh` and a workflow file `.github/workflows/ci.yml`. Always run the local script to test and commit changes locally first before pushing. If tests fail, the commit will be automatically reverted to protect the stability of the staging/production server.

## Stack-Specific Notes

Each stack has its own `AGENTS.md` in the template. After scaffolding, that file takes precedence.
