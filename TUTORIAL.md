# Tutorial: Workflow Vibe Code v2.4

Framework yang membungkus proses development jadi siklus aman:

```
Anda tulis kode  →  ./workflow-vibe-code.sh  →  otomatis:
                                          1. Commit (Conventional Commits + SemVer)
                                          2. Test suite
                                          3. Security scan
                                          4. Push ke GitHub (dengan konfirmasi)
                                          5. CI/CD auto-deploy ke VPS
```

Prinsip: Lokal dulu, VPS terakhir. Kalau tes gagal lokal, commit di-revert otomatis.

---

## Stack yang Didukung (7)

| Stack | Untuk | Contoh Project |
|---|---|---|
| **nextjs** | Web app SSR/SSG | Landing page, dashboard |
| **vue-nuxt** | Web app Vue | Admin panel, e-commerce |
| **node-api** | Backend REST/GraphQL | API server, microservice |
| **go** | Backend Go (Clean Arch) | High-perf API, microservice |
| **python** | Backend FastAPI/Django | API, ML serving |
| **mobile-expo** | Mobile cross-platform | App iOS + Android |
| **flutter** | Mobile cross-platform | App iOS + Android (Dart) |

---

## Jalur 1: Project BARU (Scaffold Otomatis)

### Dari Terminal

```bash
# Jalankan dari folder manapun (butuh path ke repo framework):
bash ~/devstack/www/workflow-vibe-code/scripts/init-project.sh nextjs my-app

# Masuk ke project
cd my-app
```

### Dari OpenCode

Di OpenCode session, ketik:
```
/scaffold nextjs my-app
```

### Apa yang Terjadi

Script otomatis:
1. Jalankan scaffolding stack (create-next-app, nuxi, flutter create, dll)
2. Copy `_common/` boilerplate (TODO.md, pre-push hook)
3. Copy stack-specific (AGENTS.md, stack.env, ci.yml, githooks, docker-compose)
4. Copy wizard (`workflow-vibe-code.sh`) + config + docs + helper scripts
5. Setup `.gitignore`, `opencode.json`, `VERSION`, `CHANGELOG.md`
6. Git init + initial commit + activate githooks

### Catatan Flutter

Flutter tidak boleh pakai hyphen (`-`) di nama project. Otomatis di-convert:
```bash
bash ~/devstack/www/workflow-vibe-code/scripts/init-project.sh flutter mobile-damkar
# → folder: mobile-damkar, package name: mobile_damkar
```

---

## Jalur 2: Project SUDAH ADA (Adopt Manual)

Untuk project yang sudah jalan dan mau pakai vibe coding workflow.

### Stage 1 — Minimal (1 menit, CUKUP UNTUK MULAI)

Cukup 2 file di root project kamu:

**File 1: `opencode.json`**
```json
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": ["AGENTS.md"]
}
```

**File 2: `AGENTS.md`** — isi sesuai project kamu:
```markdown
# Nama Project

## Dev Commands
npm run dev          # sesuaikan
npm run lint         # sesuaikan
npm run typecheck    # sesuaikan
npm test             # sesuaikan

## Verification Order
1. npm run lint
2. npm run typecheck
3. npm test

## Conventions
- Tulis aturan spesifik project di sini
- Contoh: pakai TypeScript strict, Composition API, dll
```

Selesai. Mulai OpenCode di project itu, AI langsung baca konteksnya.

### Stage 2 — Githooks (Opsional)

Tambah pre-commit hook untuk auto cek lint:

```bash
mkdir -p .githooks
# Copy dari template stack yang sesuai
cp ~/devstack/www/workflow-vibe-code/templates/nextjs/.githooks/pre-commit .githooks/
chmod +x .githooks/*
git config core.hooksPath .githooks
```

### Stage 3 — Full Infrastructure (Opsional)

Kalau mau pakai wizard SemVer + CI/CD:

```bash
# Copy wizard + config + scripts + docs dari framework
cp ~/devstack/www/workflow-vibe-code/workflow-vibe-code.sh .
cp ~/devstack/www/workflow-vibe-code/config.env .
mkdir -p scripts
cp ~/devstack/www/workflow-vibe-code/scripts/{read-config.sh,list-stacks.sh,detect-stack.sh,read-stack.sh,preflight-check.sh,collect-test-result.sh,ci-check.sh,run-tests.sh,pull-deploy-report.sh,generate_test_report.py,generate_deploy_report.py,backup.sh,setup_runner.sh} scripts/
cp ~/devstack/www/workflow-vibe-code/{WORKFLOW.md,TUTORIAL.md,STYLE_GUIDE.md,ROADMAP.md} .

# Setup .gitignore
echo "/reports/" >> .gitignore

# Git hooks
mkdir -p .githooks
cp ~/devstack/www/workflow-vibe-code/templates/_common/.githooks/pre-push .githooks/
chmod +x .githooks/*
git config core.hooksPath .githooks
```

**Tidak perlu sekaligus.** Stage 1 saja sudah cukup untuk mulai vibe coding.

---

## Alur Harian: Describe → Implement → Verify → Refine

### 1. Describe (Human)

Tulis ke AI apa yang mau dibuat. Satu fitur per prompt. Contoh:

```
Tambahkan halaman login dengan email + password.
Pakai form validation, error handling, dan redirect ke dashboard.
```

### 2. Implement (AI)

AI membaca AGENTS.md, tahu command dan conventions project, lalu implement.

### 3. Verify

```bash
# Jalankan verifikasi manual
npm run lint
npm run typecheck
npm test

# Atau pakai wizard (kalau sudah Stage 3)
./workflow-vibe-code.sh
```

### 4. Refine (Loop)

Review hasil AI, deskripsikan perbaikan, AI fix. Ulangi sampai benar.

### Commands di OpenCode

| Command | Kegunaan |
|---|---|
| `/scaffold <stack>` | Bikin project baru |
| `/review` | Review perubahan kode terakhir |
| `/fix <deskripsi>` | Investigasi dan perbaiki bug |
| `/refactor <target>` | Refactor file/modul |
| `/test <target>` | Buat/perbaiki test |

---

## 11 Tipe Commit

| # | Tipe | Bump | Kapan |
|:---:|---|---|---|
| 1 | `feat` | Minor | Fitur baru |
| 2 | `fix` | Patch | Bug fix |
| 3 | `docs` | — | Dokumentasi |
| 4 | `refactor` | — | Restructure |
| 5 | `test` | — | Tambah/improve test |
| 6 | `chore` | — | Update library, config |
| 7 | `perf` | Patch | Optimasi performa |
| 8 | `style` | — | Formatting |
| 9 | `build` | — | Sistem build |
| 10 | `ci` | — | Konfigurasi CI/CD |
| 11 | `revert` | — | Batalkan commit |

---

## Skenario Penting

### Tes Gagal — Revert

```
❌ PENGUJIAN INTEGRASI GAGAL!

Pilihan Pemulihan:
  1) Batalkan/Revert commit terakhir (recommended)
  2) Biarkan commit tetap ada
```

Pilih 1: commit dibatalkan, kode tetap aman di editor.

### Push ke Branch Terlindungi

Wizard otomatis deteksi dan minta konfirmasi. Ketik `y` untuk lanjut, `n` untuk batal.

### Tes Gagal di Project Existing

```bash
npm run lint          # cek error
npm run typecheck     # cek type error
npm test              # jalankan test
```

Perbaiki error, coba lagi.

---

## Troubleshooting

| Masalah | Solusi |
|---|---|
| "Tidak ada stack terdeteksi" | Pastikan file stack ada: `package.json`, `pubspec.yaml`, `go.mod`, `requirements.txt` |
| "Hook tidak jalan" | `git config core.hooksPath .githooks && chmod +x .githooks/*` |
| "Push DITOLAK pre-push" | `ALLOW_PROTECTED_PUSH=1 git push origin main` |
| "Init project gagal: not valid Dart package name" | Ganti hyphen ke underscore: `mobile-app` → `mobile_app` |
| "Test report kosong" | Tambah jest-junit (Node) atau `--junitxml` (Python) ke test config |

---

## Setup VPS untuk CI/CD (Sekali per VPS)

```bash
# 1. SSH ke VPS, buat user
adduser deploy
usermod -aG docker deploy
su - deploy

# 2. Jalankan setup
bash setup_runner.sh

# 3. Daftarkan runner ke GitHub (ikuti instruksi di akhir output)

# 4. Setup deploy path
sudo mkdir -p /opt/myapp
sudo chown deploy:deploy /opt/myapp
cd /opt/myapp && git clone <repo> .
```

---

## Konfigurasi `config.env`

```bash
PROJECT_NAME="My App"
BANNER_NAME="My App"
DEPLOY_PATH="/opt/myapp"
DEPLOY_SUBREPOS=""                       # sub-repo (kosongkan kalau monorepo)
PROTECTED_BRANCHES="main master production"
CI_TRIGGER_BRANCHES="staging main"
HEALTH_ENDPOINT=""                      # kosongkan untuk skip
HEALTH_GREP_STRING=""
SUPPORTED_STACKS=""                      # kosongkan = auto-detect
```

Override lokal tanpa edit file ter-track:
```bash
cp config.env config.local.env  # di-ignore git
```

---

## Struktur Framework

```
workflow-vibe-code/
├── opencode.json                    # OpenCode config (commands + skills)
├── AGENTS.md                        # Instruksi AI workflow
├── config.env                       # Konfigurasi project
├── workflow-vibe-code.sh             # Wizard commit + test + deploy
├── scripts/
│   ├── init-project.sh              # Scaffold project baru
│   ├── detect-stack.sh              # Auto-detect stack
│   ├── read-stack.sh                # Baca field manifest
│   ├── read-config.sh               # Baca field config.env
│   ├── list-stacks.sh               # Daftar stack tersedia
│   ├── preflight-check.sh           # Cek disk/network/tools
│   ├── ci-check.sh                  # Parallel lint+test+security
│   ├── collect-test-result.sh       # Adapter test report per stack
│   ├── generate_test_report.py      # HTML test report
│   ├── generate_deploy_report.py    # HTML deploy report
│   ├── pull-deploy-report.sh        # Download deploy artifact
│   ├── setup_runner.sh             # Setup VPS runner
│   ├── backup.sh                    # Pre-deploy backup
│   └── run-tests.sh                # Framework self-test
├── templates/
│   ├── _common/                     # Shared: TODO.md, pre-push hook
│   ├── nextjs/                       # + AGENTS.md, stack.env, ci.yml, githooks, etc
│   ├── vue-nuxt/
│   ├── node-api/
│   ├── python/
│   ├── mobile-expo/
│   ├── flutter/                      # + starter code (lib/main.dart, app.dart, dll)
│   └── go/
├── tests/                            # bats self-test (33 test cases)
└── .github/workflows/ci.yml         # CI/CD pipeline
```

---

## FAQ

**Q: Pakai editor apa?**
A: Apapun. VSCode, Vim, JetBrains. Framework tidak peduli editor.

**Q: Bisa di Windows?**
A: Pakai WSL2. Native Windows tidak support.

**Q: Skip wizard, commit manual?**
A: Bisa, tapi tidak ada SemVer bump, changelog, atau test otomatis.

**Q: Pakai pnpm/bun/yarn?**
A: Otomatis dideteksi dari lockfile (`pnpm-lock.yaml`, `bun.lock`, `yarn.lock`, `package-lock.json`).

**Q: Deploy tanpa GitHub Actions?**
A: Bisa. `git pull origin main && docker compose up -d --build` di VPS.

**Q: Tambah stack baru?**
A: Buat folder `templates/<stack>/` + `AGENTS.md` + `stack.env`. Tidak perlu edit script pusat.
