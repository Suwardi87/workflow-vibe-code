#!/usr/bin/env bash
# ==============================================================================
# scripts/init-project.sh — Scaffold project baru dari template
# ==============================================================================
# Usage:
#   ./scripts/init-project.sh <stack> <project-name>
#
# Stack list dinamis (auto-detected dari templates/):
#   bash scripts/list-stacks.sh
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PARENT_DIR_ABS="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$PARENT_DIR_ABS/templates"

STACK="${1:-}"
NAME="${2:-my-project}"

# -----------------------------------------------------------------------------
# Dynamic usage (baca dari list-stacks.sh)
# -----------------------------------------------------------------------------
usage() {
    echo "Usage: $0 <stack> <project-name>"
    echo ""
    echo "Stacks available:"
    if [ -x "$SCRIPT_DIR/list-stacks.sh" ]; then
        "$SCRIPT_DIR/list-stacks.sh" | sed 's/^/  - /'
    else
        # Fallback kalau list-stacks.sh tidak ada
        echo "  - nextjs        Next.js + TypeScript + Tailwind"
        echo "  - vue-nuxt      Vue 3 + Nuxt + TypeScript + Tailwind"
        echo "  - node-api      Node.js + Express + TypeScript"
        echo "  - python        Python + FastAPI"
        echo "  - mobile-expo   React Native + Expo + TypeScript"
        echo "  - flutter       Flutter + Dart"
    fi
    echo ""
    echo "Example:"
    echo "  $0 nextjs my-app"
    exit 1
}

if [ -z "$STACK" ]; then
    usage
fi

# Verify stack exists di templates/
if [ ! -d "$TEMPLATE_DIR/$STACK" ]; then
    echo "❌ Unknown stack: $STACK"
    echo "Available stacks:"
    if [ -x "$SCRIPT_DIR/list-stacks.sh" ]; then
        "$SCRIPT_DIR/list-stacks.sh" | sed 's/^/  - /'
    fi
    exit 1
fi

echo "🚀 Scaffolding $STACK project: $NAME"
echo ""

# =============================================================================
# 1. Stack-specific scaffold (create project structure)
# =============================================================================
case "$STACK" in
    nextjs)
        npx create-next-app@latest "$NAME" \
            --typescript --tailwind --eslint --app \
            --src-dir --import-alias "@/*" --use-npm --yes
        ;;
    vue-nuxt)
        npx nuxi@latest init "$NAME" --defaults
        ;;
    node-api)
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
        npx create-expo-app@latest "$NAME" --template blank-typescript
        ;;
    flutter)
        # A8.4 — Flutter scaffold
        # Flutter/Dart requires underscores in package names (no hyphens)
        FLUTTER_NAME="${NAME//-/_}"
        if command -v flutter >/dev/null 2>&1; then
            flutter create "$FLUTTER_NAME" --org com.example --project-name "$FLUTTER_NAME"
            # Kalau user pakai hyphen di nama folder, rename hasil flutter create
            if [ "$FLUTTER_NAME" != "$NAME" ]; then
                mv "$FLUTTER_NAME" "$NAME"
            fi
        else
            echo "⚠ flutter CLI tidak tersedia. Membuat struktur manual saja."
            mkdir -p "$NAME"/{lib/{core/{constants,theme,widgets},routes,features},test}
        fi
        ;;
    *)
        echo "❌ Unknown stack: $STACK"
        usage
        ;;
esac

# =============================================================================
# 2. Copy template files (B2 — merge _common/ + stack-specific)
# =============================================================================
echo "📦 Copying workflow assets..."

# B2 — Copy _common/ FIRST (shared boilerplate: TODO.md, pre-push hook)
if [ -d "$TEMPLATE_DIR/_common" ]; then
    echo "  → from _common/ (shared boilerplate):"
    for item in "$TEMPLATE_DIR/_common"/*; do
        [ -e "$item" ] || continue
        cp -r "$item" "$NAME/"
        echo "    copied $(basename "$item")"
    done
    for hidden in "$TEMPLATE_DIR/_common"/.*; do
        h_name=$(basename "$hidden")
        case "$h_name" in .|..) continue ;; esac
        cp -r "$hidden" "$NAME/"
        echo "    copied $h_name"
    done
fi

# A8.1 — Copy stack-specific overrides SECOND (overrides _common/ kalau ada)
if [ -d "$TEMPLATE_DIR/$STACK" ]; then
    echo "  → from $STACK/ (stack-specific):"
    for item in "$TEMPLATE_DIR/$STACK"/*; do
        item_name=$(basename "$item")
        # Skip pubspec.yaml/lib/test untuk flutter (flutter create sudah generate)
        if [ "$STACK" = "flutter" ] && [ "$item_name" = "pubspec.yaml" ]; then
            echo "    skip $item_name (already generated by flutter create)"
            continue
        fi
        if [ "$STACK" = "flutter" ] && [ "$item_name" = "lib" ]; then
            echo "    skip $item_name (already generated by flutter create)"
            continue
        fi
        if [ "$STACK" = "flutter" ] && [ "$item_name" = "test" ]; then
            echo "    skip $item_name (already generated by flutter create)"
            continue
        fi
        cp -r "$item" "$NAME/"
        echo "    copied $item_name"
    done

    # Hidden files (.githooks, .github, .gitignore)
    for hidden in "$TEMPLATE_DIR/$STACK"/.*; do
        h_name=$(basename "$hidden")
        case "$h_name" in .|..) continue ;; esac
        cp -r "$hidden" "$NAME/"
        echo "    copied $h_name"
    done
fi

# =============================================================================
# 3. Copy workflow wizard + config (dari root framework)
# =============================================================================
echo "🔧 Copying workflow wizard + config..."
cp "$PARENT_DIR_ABS/workflow-vibe-code.sh" "$NAME/"
chmod +x "$NAME/workflow-vibe-code.sh"

# Copy config.env (user bisa edit sesuai branding project baru)
if [ -f "$PARENT_DIR_ABS/config.env" ]; then
    cp "$PARENT_DIR_ABS/config.env" "$NAME/"
fi

# =============================================================================
# 4. Copy docs (WORKFLOW, TUTORIAL, STYLE_GUIDE, ROADMAP) dari root
# =============================================================================
for doc in WORKFLOW.md TUTORIAL.md STYLE_GUIDE.md ROADMAP.md; do
    if [ -f "$PARENT_DIR_ABS/$doc" ]; then
        cp "$PARENT_DIR_ABS/$doc" "$NAME/"
    fi
done

# =============================================================================
# 5. Copy scripts (helper yang dipakai wizard)
# =============================================================================
mkdir -p "$NAME/scripts"
for s in read-config.sh list-stacks.sh detect-stack.sh read-stack.sh \
         preflight-check.sh collect-test-result.sh ci-check.sh run-tests.sh \
         pull-deploy-report.sh generate_test_report.py generate_deploy_report.py \
         backup.sh setup_runner.sh; do
    if [ -f "$PARENT_DIR_ABS/scripts/$s" ]; then
        cp "$PARENT_DIR_ABS/scripts/$s" "$NAME/scripts/"
        chmod +x "$NAME/scripts/$s" 2>/dev/null || true
    fi
done

# =============================================================================
# 6. Setup .gitignore (tambah /reports/ kalau belum ada)
# =============================================================================
if [ -f "$NAME/.gitignore" ]; then
    if ! grep -q "^/reports/" "$NAME/.gitignore"; then
        printf "\n# Workflow vibe-code: laporan lokal\n/reports/\n" >> "$NAME/.gitignore"
    fi
else
    printf "/reports/\nnode_modules/\n.env\n" > "$NAME/.gitignore"
fi

# =============================================================================
# 7. Create minimal opencode.json
# =============================================================================
cat > "$NAME/opencode.json" << 'OPCJSON'
{
    "$schema": "https://opencode.ai/config.json",
    "instructions": ["AGENTS.md", "WORKFLOW.md", "TUTORIAL.md", "STYLE_GUIDE.md", "ROADMAP.md"],
    "skills": {
        "paths": [".opencode/skills"]
    },
    "formatter": true,
    "command": {
        "review": {
            "description": "Review recent code changes for quality and issues",
            "prompt": "Review the most recent changes. Run git diff to see what changed. Check for: bugs, security issues, missing tests, style violations, and dead code. Report findings concisely."
        },
        "fix": {
            "description": "Investigate and fix a reported bug",
            "prompt": "Investigate and fix the reported issue. Read relevant code, identify root cause, implement fix, run tests to verify. The issue description follows this command."
        },
        "refactor": {
            "description": "Refactor a specific file or module",
            "prompt": "Refactor the target code. Keep behavior identical. Improve readability, structure, and follow existing patterns. Run tests after to confirm no regressions. The target follows this command."
        },
        "test": {
            "description": "Generate or improve tests for specific code",
            "prompt": "Write or improve tests for the specified code. Follow existing test patterns in the repo. Run the tests to verify they pass. The target follows this command."
        }
    }
}
OPCJSON

# Copy .opencode/skills/ dari framework kalau ada
if [ -d "$PARENT_DIR_ABS/.opencode/skills" ]; then
    mkdir -p "$NAME/.opencode/skills"
    cp -r "$PARENT_DIR_ABS/.opencode/skills/"* "$NAME/.opencode/skills/" 2>/dev/null || true
fi

# =============================================================================
# 8. Init git + activate hooks (A8.3 fix)
# =============================================================================
cd "$NAME"
git init -q
git add -A
git commit -q -m "Initial scaffold from $STACK template with Vibe Coding workflows" || \
    git commit -q -m "Initial commit"

# A8.3 — Activate hooks via core.hooksPath
if [ -d ".githooks" ]; then
    git config core.hooksPath .githooks
    echo "✓ Git hooks activated (core.hooksPath = .githooks)"
    chmod +x .githooks/* 2>/dev/null || true
fi

cd - >/dev/null

echo ""
echo "✅ Done! Project created at: $NAME/"
echo ""
echo "Next steps:"
echo "  cd $NAME"
echo "  # Edit config.env sesuai branding project Anda"
echo "  # Mulai koding, lalu jalankan:"
echo "  ./workflow-vibe-code.sh"
