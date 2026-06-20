# Go Template

Stack-specific notes untuk Go (Golang) project dengan pola Clean Architecture.

## Dev Commands
```bash
go mod download         # install dependencies
go run ./...            # start dev server (atau go run main.go)
go build ./...          # compile semua packages
go vet ./...            # static analysis (VERIFY — run before commit)
go test ./...           # run tests
go test -cover ./...    # tests dengan coverage report
gosec ./...             # security scan (kalau terinstal)
govulncheck ./...       # vulnerability check (kalau terinstal)
```

## Verification Order
1. `go vet ./...`
2. `go test -cover ./...` (sekali jalan, dapat status + coverage)

## Architecture (Clean Architecture)

Arah dependensi: `delivery (HTTP) → usecase (Business) → repository (Data) → platform (DB)`

```
cmd/
├── <app-name>/
│   └── main.go                 # entry point
internal/
├── delivery/                   # HTTP handler / gRPC
│   └── http/
│       └── <module>_handler.go
├── usecase/                    # business logic
│   └── <module>_usecase.go
├── repository/                 # data access layer
│   └── <module>_repository.go
├── platform/                   # DB, Redis, external services
│   ├── postgres/
│   └── redis/
└── config/                     # env loading
migrations/                     # SQL migrations
```

## Conventions
- **Error handling eksplisit:** wajib cek `if err != nil` di setiap tingkat. Jangan pernah pakai `_`.
- **Wrap error dengan konteks:** `fmt.Errorf("gagal ambil data: %w", err)`
- **DB transaction isolation:** `READ COMMITTED` (hindari SERIALIZABLE di pq driver)
- **Repository split kalau kompleks:**
  - `*_repository.go` (struct + main funcs)
  - `*_query.go` (SQL constants)
  - `*_helper.go` (struct mapping)
- **Audit log:** setiap perubahan stok/data penting wajib catat ke tabel audit

## Gotchas
- `go test -cover ./...` jalankan SEKALI saja (jangan double-run untuk coverage)
- Check `go env GOPATH` kalau binary tidak ketemu di PATH
- `go.mod` butuh `go 1.23` atau lebih baru di directive `go`
- Untuk hot reload dev: `air` (install: `go install github.com/cosmtrek/air@latest`)
