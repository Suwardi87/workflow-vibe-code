# Workflow Vibe Code

> AI-assisted development workflow framework dengan pipeline **Lokal Dulu, VPS Terakhir**.
> Human provides vision, AI implements. Commit-First, Auto-Revert on failure.

[![Version](https://img.shields.io/badge/version-2.0.0-blue)](VERSION)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Stacks](https://img.shields.io/badge/stacks-6-orange)](templates/)

## Apa Ini?

Workflow Vibe Code adalah framework yang membungkus proses development AI-assisted
menjadi siklus yang aman dan terverifikasi:

1. **Describe** — tulis fitur dalam bahasa natural
2. **Scaffold** — pilih stack dari 6 template (nextjs, vue-nuxt, node-api, python, mobile-expo, flutter)
3. **Implement** — AI menulis kode
4. **Verify** — `./workflow-vibe-code.sh` jalan commit + lint + test + security + push otomatis
5. **Refine** — loop kalau ada yang gagal (auto-revert tersedia)

## Quick Start

```bash
# Scaffold project baru (pilih stack: nextjs/vue-nuxt/node-api/python/mobile-expo/flutter)
./scripts/init-project.sh nextjs my-app
cd my-app

# Setiap selesai fitur:
./workflow-vibe-code.sh
```

## Konfigurasi

Edit `config.env` di root untuk branding & deployment:

```bash
PROJECT_NAME="My Project"
DEPLOY_PATH="/opt/myproject"
PROTECTED_BRANCHES="main master production"
```

Override lokal tanpa edit file ter-track:
```bash
cp config.env config.local.env  # edit config.local.env
```

## Komponen Utama

| File | Fungsi |
|---|---|
| `workflow-vibe-code.sh` | Wizard 5-tahap: commit → docker → test → security → push |
| `config.env` | Single source of truth untuk branding, path, branch protection |
| `scripts/init-project.sh` | Scaffold project baru dari template |
| `scripts/setup_runner.sh` | Setup VPS self-hosted GitHub Actions runner |
| `scripts/read-config.sh` | Helper baca config.env dari script lain |
| `scripts/list-stacks.sh` | Daftar stack yang didukung |
| `scripts/generate_test_report.py` | HTML report dari test result |
| `scripts/generate_deploy_report.py` | HTML report dari deployment |
| `templates/<stack>/` | Template per stack (hook, CI, AGENTS.md, dll) |

## Stack yang Didukung

```bash
$ bash scripts/list-stacks.sh
flutter
mobile-expo
nextjs
node-api
python
vue-nuxt
```

## Dokumentasi

- [AGENTS.md](AGENTS.md) — Aturan main kolaborasi AI
- [WORKFLOW.md](WORKFLOW.md) — Filosofi Commit-First + alur 5 tahap
- [TUTORIAL.md](TUTORIAL.md) — Step-by-step untuk developer baru
- [ROADMAP.md](ROADMAP.md) — 6 langkah operasional harian
- [STYLE_GUIDE.md](STYLE_GUIDE.md) — Standar kode per stack + Conventional Commits

## License

MIT — lihat [LICENSE](LICENSE).
