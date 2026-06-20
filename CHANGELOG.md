# Changelog — Workflow Vibe Code

Semua perubahan penting framework akan dicatat di sini.
Format: [Keep a Changelog](https://keepachangelog.com/) + [SemVer](https://semver.org/).

---

## [v2.3.0] — 2026-06-20 — Final Complete Release

### Added
- **Stack Go** sebagai template ke-7 (templates/go/) — Clean Architecture, single-pass test+coverage
- **Framework self-test** via bats (33 test cases di tests/)
  - tests/list-stacks.bats (5 test)
  - tests/read-config.bats (5 test)
  - tests/read-stack.bats (6 test)
  - tests/detect-stack.bats (10 test)
  - tests/syntax-check.bats (7 test)
- **scripts/run-tests.sh** — test runner dengan --tap option untuk CI
- **scripts/ci-check.sh** — parallel lint+test+security untuk non-interactive use
- **STYLE_GUIDE.md** section Go dengan note 'go test -cover SEKALI saja'
- **TUTORIAL.md** update stack table dari 6 → 7

### Bukti Plugin Registry Works
- Tambah stack Go = 1 folder + 1 manifest (stack.env)
- Nol edit bash pusat (workflow-vibe-code.sh, init-project.sh, setup_runner.sh)
- detect-stack otomatis kenali Go via go.mod

---

## [v2.2.0] — 2026-06-20 — Docs Lengkap + Test Adapter

### Added
- **C1 — Test report adapter per stack** di scripts/collect-test-result.sh
  - Parser: Node/Jest (junit.xml), Python/pytest (log), Flutter (log), Go (log)
- **C3 — STYLE_GUIDE.md** lengkap untuk 6 stack (Flutter, Next.js, Node-API, Python, Expo, Vue)
- **C5 — scripts/pull-deploy-report.sh** — download artifact dari GitHub via gh CLI
- **C6 — scripts/preflight-check.sh** — cek disk/network/tools sebelum wizard jalan
- **C7 — WSL compatibility** — TTY guard + 'explorer.exe' instruction di TUTORIAL
- **TUTORIAL.md** rewrite komprehensif (589 baris, Bahasa Indonesia)

### Fixed
- vue-nuxt template parity: tambah ci.yml, pre-commit hook, VERSION, CHANGELOG, docker-compose
- Semua 6 stack sekarang punya template setara (9 file masing-masing)

---

## [v2.1.0] — 2026-06-20 — Plugin Registry + Scalability Unlock

### Added — Game Changer
- **B1 — Plugin registry pattern** via stack.env manifest
  - 7 file templates/<stack>/stack.env sebagai single source of truth
  - scripts/read-stack.sh untuk baca field manifest
  - scripts/detect-stack.sh untuk auto-detect stack dari file
  - Menambah stack baru = 1 folder + 1 manifest, NOL edit bash pusat
- **B2 — templates/_common/** boilerplate hoisting (DRY -80%)
  - TODO.md dan .githooks/pre-push di-hoist dari 5 duplikasi
- **B4 — Package manager detection** (pnpm/yarn/bun/npm) otomatis dari lockfile
- **B5 — VERSION source cross-stack** — Flutter baca pubspec.yaml langsung
- **B9 — 11 Conventional Commit types** di menu wizard (sebelumnya 6)
- **B10 — mobile-expo AGENTS.md** fix (AppRegistry vs Expo Router)

### Changed — Big Refactor
- **B6 — workflow-vibe-code.sh refactor pakai manifest** (-86 lines hardcoded)

---

## [v2.0.0] — 2026-06-20 — Stop Bleeding (P0 Fixes)

### Fixed — 58 P0 bugs (15 di wizard utama)
- **A1** — pre-commit hook hardcoded npm — Flutter/Go/Python crash
- **A2** — Python pre-commit permission 644 → 755 (hook tidak jalan)
- **A3** — Python missing pre-push (sekarang lengkap)
- **A4** — mobile-expo pre-push branch detection bug
- **A5** — node-api pre-push branch detection bug (sama dengan A4)
- **A6** — Root CI references missing files (SESSION_RULES.md dll)
- **A7** — Root CI hardcode /opt/frozen-pos/frelence typo
- **A8** — Root CI hardcode health check 'frozen' string
- **A9** — Flutter CI build iOS di ubuntu-latest (pasti fail)
- **C1** — workflow-vibe-code.sh auto-push konflik dengan pre-push hook
- **C2** — generate_test_report.py tidak pernah dipanggil
- **C3** — reports/test/result.json tidak pernah dihasilkan
- **E3** — Refactor dari .backup hilangkan test_suite.py wiring

### Added
- **A1 — config.env** — hybrid branding (default Vibe Code Workflow, override Frozen POS)
- **scripts/read-config.sh** — helper baca config.env
- **scripts/list-stacks.sh** — daftar stack dari filesystem registry
- **A2 — LICENSE** (MIT), **README.md** publik, **VERSION** 2.0.0 untuk framework
- **A3 — scripts/backup.sh** untuk pre-deploy backup tarball
- **A7 — scripts/collect-test-result.sh** + wiring generate_test_report.py
- **A11 — Commit signature verification** di CI deploy job
- **A12 — Dokumentasi sync** (WORKFLOW/ROADMAP/TUTORIAL/STYLE_GUIDE rujuk config.env)

### Security
- **A6 — Trap SIGINT/SIGTERM** supaya Ctrl+C tidak tinggal commit setengah-jadian
- **A6 — TTY guard** untuk ANSI color codes (log file bersih)
- **A6 — Revert logic** tangani initial commit + new files
- **A6 — Secret guard** sebelum commit (.env, *.key, secret)
- **A9 — setup_runner.sh:** dynamic DEPLOY_PATH dari config, conditional install,
  SHA256 checksum verification, pinned gosec installer, least privilege
- **A10 — HTML escape** semua user-controlled field (CWE-79 prevention)
- **A11 — CI runner isolation** strategy (validate ke hosted, deploy self-hosted)

### Removed
- workflow-vibe-code.sh.backup (file obsolete)
- scripts/__pycache__/*.pyc dari git tracking
- 3448 file node_modules yang salah ter-track

---

## [v1.0.0] — 2026-06-13 — Initial Release

Initial commit: enterprise vibe coding workflow framework.
- 6 stack templates: nextjs, vue-nuxt, node-api, python, mobile-expo, flutter
- workflow-vibe-code.sh wizard 5 tahap (commit + docker + test + security + push)
- Banyak bug P0 yang kemudian di-fix di v2.0.0

---

[Unreleased]: https://example.com/compare/v2.3.0/HEAD
[v2.3.0]: https://example.com/releases/v2.3.0
[v2.2.0]: https://example.com/releases/v2.2.0
[v2.1.0]: https://example.com/releases/v2.1.0
[v2.0.0]: https://example.com/releases/v2.0.0
[v1.0.0]: https://example.com/releases/v1.0.0
