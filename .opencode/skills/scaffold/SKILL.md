---
name: scaffold
description: Scaffold a new project from a template stack. Use when user runs /scaffold or says "scaffold", "create project", "new project", "init project". Stacks: nextjs, vue-nuxt, node-api, python, mobile-expo.
---

# Scaffold Project

## Stacks
- `nextjs` — Next.js + TypeScript + Tailwind
- `vue-nuxt` — Vue 3 + Nuxt + TypeScript + Tailwind
- `node-api` — Node.js + Express + TypeScript
- `python` — Python + FastAPI + uv/pip
- `mobile-expo` — React Native + Expo + TypeScript

## Steps

1. Ask the user for the project name and target directory (default: current directory).
2. Confirm the stack matches what they want.
3. Run the appropriate scaffolding command:
   - **nextjs**: `npx create-next-app@latest <name> --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm --yes`
   - **vue-nuxt**: `npx nuxi@latest init <name> --defaults && cd <name> && npx nuxi module add @nuxt/ui`
   - **node-api**: Manually create structure with `package.json`, `tsconfig.json`, `src/`, install express, typescript, nodemon, eslint
   - **python**: Manually create structure with `pyproject.toml` or `requirements.txt`, `app/`, `tests/`
   - **mobile-expo**: `npx create-expo-app@latest <name> --template blank-typescript`
4. Copy the stack-specific `AGENTS.md` from `templates/<stack>/AGENTS.md` into the new project root.
5. Create a minimal `opencode.json` in the new project:
   ```json
   {
     "$schema": "https://opencode.ai/config.json",
     "instructions": ["AGENTS.md"]
   }
   ```
6. Initialize git: `git init && git add -A && git commit -m "Initial scaffold from <stack> template"`
7. Print a summary of what was created and the first dev command to run.

## After Scaffold
Tell the user to:
- `cd <name>` into the new project
- Start the dev server
- Describe their first feature to begin vibe coding
