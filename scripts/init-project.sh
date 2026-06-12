#!/bin/bash
set -euo pipefail

STACK="${1:-}"
NAME="${2:-my-project}"

usage() {
  echo "Usage: ./scripts/init-project.sh <stack> <project-name>"
  echo ""
  echo "Stacks:"
  echo "  nextjs        Next.js + TypeScript + Tailwind"
  echo "  vue-nuxt      Vue 3 + Nuxt + TypeScript + Tailwind"
  echo "  node-api      Node.js + Express + TypeScript"
  echo "  python        Python + FastAPI"
  echo "  mobile-expo   React Native + Expo + TypeScript"
  exit 1
}

if [ -z "$STACK" ]; then
  usage
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/../templates"

case "$STACK" in
  nextjs)
    echo "Scaffolding Next.js project: $NAME"
    npx create-next-app@latest "$NAME" \
      --typescript --tailwind --eslint --app \
      --src-dir --import-alias "@/*" --use-npm --yes
    ;;
  vue-nuxt)
    echo "Scaffolding Nuxt project: $NAME"
    npx nuxi@latest init "$NAME" --defaults
    ;;
  node-api)
    echo "Scaffolding Node API project: $NAME"
    mkdir -p "$NAME/src/"{routes,controllers,services,models,middleware,types,lib}
    cat > "$NAME/package.json" << 'PKGJSON'
{
  "name": "PROJECT_NAME",
  "version": "0.1.0",
  "type": "module",
  "scripts": {
    "dev": "tsx watch src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "lint": "eslint src/",
    "typecheck": "tsc --noEmit",
    "test": "vitest run",
    "test:watch": "vitest"
  }
}
PKGJSON
    cat > "$NAME/tsconfig.json" << 'TSCONFIG'
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["src"]
}
TSCONFIG
    ;;
  python)
    echo "Scaffolding Python project: $NAME"
    mkdir -p "$NAME/"{app/{routers,schemas,models,services},tests}
    cat > "$NAME/requirements.txt" << 'REQTXT'
fastapi
uvicorn[standard]
pydantic
pytest
httpx
ruff
REQTXT
    ;;
  mobile-expo)
    echo "Scaffolding Expo project: $NAME"
    npx create-expo-app@latest "$NAME" --template blank-typescript
    ;;
  *)
    echo "Unknown stack: $STACK"
    usage
    ;;
esac

if [ -f "$TEMPLATE_DIR/$STACK/AGENTS.md" ]; then
  cp "$TEMPLATE_DIR/$STACK/AGENTS.md" "$NAME/AGENTS.md"
  echo "Copied AGENTS.md template"
fi

# Copy CI/CD and Vibe Coding workflow setup to the newly scaffolded project
echo "Copying CI/CD and Vibe Coding workflow assets..."
SCRIPT_DIR_ABS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR_ABS="$(cd "$SCRIPT_DIR_ABS/.." && pwd)"

# Copy WORKFLOW.md and workflow runner script
if [ -f "$PARENT_DIR_ABS/WORKFLOW.md" ]; then
  cp "$PARENT_DIR_ABS/WORKFLOW.md" "$NAME/WORKFLOW.md"
fi
if [ -f "$PARENT_DIR_ABS/TUTORIAL.md" ]; then
  cp "$PARENT_DIR_ABS/TUTORIAL.md" "$NAME/TUTORIAL.md"
fi
if [ -f "$PARENT_DIR_ABS/STYLE_GUIDE.md" ]; then
  cp "$PARENT_DIR_ABS/STYLE_GUIDE.md" "$NAME/STYLE_GUIDE.md"
fi
if [ -f "$PARENT_DIR_ABS/ROADMAP.md" ]; then
  cp "$PARENT_DIR_ABS/ROADMAP.md" "$NAME/ROADMAP.md"
fi
if [ -f "$PARENT_DIR_ABS/workflow-vibe-code.sh" ]; then
  cp "$PARENT_DIR_ABS/workflow-vibe-code.sh" "$NAME/workflow-vibe-code.sh"
  chmod +x "$NAME/workflow-vibe-code.sh"
fi

# Copy scripts folder containing report generators
mkdir -p "$NAME/scripts"
if [ -f "$PARENT_DIR_ABS/scripts/generate_test_report.py" ]; then
  cp "$PARENT_DIR_ABS/scripts/generate_test_report.py" "$NAME/scripts/"
  chmod +x "$NAME/scripts/generate_test_report.py"
fi
if [ -f "$PARENT_DIR_ABS/scripts/generate_deploy_report.py" ]; then
  cp "$PARENT_DIR_ABS/scripts/generate_deploy_report.py" "$NAME/scripts/"
  chmod +x "$NAME/scripts/generate_deploy_report.py"
fi
if [ -f "$PARENT_DIR_ABS/scripts/setup_runner.sh" ]; then
  cp "$PARENT_DIR_ABS/scripts/setup_runner.sh" "$NAME/scripts/"
  chmod +x "$NAME/scripts/setup_runner.sh"
fi

# Copy .github/workflows/ci.yml
mkdir -p "$NAME/.github/workflows"
if [ -f "$PARENT_DIR_ABS/.github/workflows/ci.yml" ]; then
  cp "$PARENT_DIR_ABS/.github/workflows/ci.yml" "$NAME/.github/workflows/"
fi

# Setup .gitignore in new project to ignore reports/
if [ -f "$NAME/.gitignore" ]; then
  if ! grep -q "reports/" "$NAME/.gitignore"; then
    echo -e "\n# Reports\nreports/" >> "$NAME/.gitignore"
  fi
else
  echo "reports/" > "$NAME/.gitignore"
fi

cat > "$NAME/opencode.json" << 'OPCJSON'
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": ["AGENTS.md", "WORKFLOW.md", "TUTORIAL.md", "STYLE_GUIDE.md", "ROADMAP.md"]
}
OPCJSON

cd "$NAME"
git init && git add -A && git commit -m "Initial scaffold from $STACK template with Vibe Coding workflows"

echo ""
echo "Done! Project created at: $NAME/"
echo "Next: cd $NAME && run dev server"
