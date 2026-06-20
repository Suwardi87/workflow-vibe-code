# 🎨 Coding Style Guide & Development Standard

Panduan ini mendefinisikan aturan penulisan kode, arsitektur, dan standardisasi gaya pengkodean (*coding style*) untuk seluruh proyek di bawah ekosistem **Workflow Vibe Code**. Semua pengembang dan AI wajib mematuhi panduan ini demi konsistensi basis kode.

---

## 🏛️ 1. Standar Arsitektur Backend (Go)

Proyek Go menggunakan pola **Clean Architecture** dengan arah ketergantungan:  
`delivery (HTTP/Handler) ──► usecase (Business Logic) ──► repository (Data Access) ──► platform (DB/Redis)`

### Aturan Kode Backend:
* **Penanganan Error:** Wajib ditangani secara eksplisit pada setiap tingkatan. Jangan pernah mengabaikan error (`_`).
  ```go
  res, err := repository.FindByID(id)
  if err != nil {
      return nil, fmt.Errorf("gagal mengambil data: %w", err)
  }
  ```
* **Pencatatan Stok (Mandatory Stock Movement):** Setiap perubahan jumlah stok barang wajib mencatat riwayat pergerakannya ke dalam modul/tabel `pergerakan_stok` untuk kebutuhan audit log.
* **Transaksi Database:** Gunakan tingkat isolasi transaksi `READ COMMITTED`. Hindari tingkat `SERIALIZABLE` karena potensi kegagalan transaksi yang tinggi pada driver PostgreSQL Go (`pq`).
* **Pemisahan File Besar:** Modul repository yang memiliki query kompleks harus dipecah menjadi 3 file:
  1. `*_repository.go` (Definisi struct dan fungsi utama)
  2. `*_query.go` (Konstanta SQL Query)
  3. `*_helper.go` (Fungsi pemetaan struct database ke domain)

---

## 🎨 2. Standar Frontend (Vue 3 + Vite + TypeScript)

### Aturan Kode Frontend:
* **Tailwind CSS v4:** Proyek ini menggunakan **Tailwind CSS v4** yang berbasis variabel CSS langsung di berkas CSS utama. **Dilarang keras membuat atau memodifikasi file `tailwind.config.js`**.
* **Gaya Penulisan Komponen:** Gunakan `<script setup lang="ts">` (Composition API) untuk semua komponen Vue baru.
* **Penanganan Error API:** Jangan melakukan penanganan error toast manual berulang-ulang pada setiap komponen. Interseptor Axios global di `src/shared/utils/api-client.ts` secara otomatis menampilkan notifikasi toast (`vue-sonner`) untuk setiap HTTP error dari backend.
* **Struktur File:**
  * `src/layouts/` : Kerangka tampilan halaman (misal: Sidebar Layout, Auth Layout).
  * `src/pages/` : Komponen halaman yang terikat ke router.
  * `src/features/` : Komponen spesifik fitur, store Pinia, dan logika bisnis terkait fitur tersebut.

---

## 🔒 3. Keamanan & Sanitasi Kode (Security First)

* **Validasi Input:** Gunakan validasi input yang ketat baik di frontend maupun backend sebelum memproses data.
* **CORS & Rate Limiting:** Jangan pernah menonaktifkan atau melonggarkan konfigurasi CORS origin whitelist dan rate limiting global di lingkungan produksi.
* **Sanitasi SQL & XSS:** Gunakan parameter binding (prepared statements) untuk query SQL untuk menghindari SQL Injection, dan sanitasi input string untuk mencegah serangan Cross-Site Scripting (XSS).

---

## 📝 4. Standardisasi Pesan Commit & Rilis

Semua commit wajib mengikuti format **Conventional Commits** secara konsisten melalui interaksi `./workflow-vibe-code.sh`:

| Tipe Commit | Tujuan Penggunaan | Contoh Format | Kenaikan Versi |
| :--- | :--- | :--- | :--- |
| `feat` | Penambahan fitur baru | `feat(auth): tambah login MFA` | Minor (`1.0.0` -> `1.1.0`) |
| `fix` | Perbaikan bug/error | `fix(pos): atasi struk terpotong` | Patch (`1.1.0` -> `1.1.1`) |
| `perf` | Optimasi performa tanpa ubah fungsi | `perf(db): index query user` | Patch |
| `refactor` | Restrukturisasi kode tanpa merubah fungsi | `refactor(db): optimasi query index` | Tidak ada |
| `revert` | Membatalkan commit sebelumnya | `revert: hapus fitur X` | Tidak ada |
| `docs` | Perubahan dokumentasi | `docs: perbarui panduan setup` | Tidak ada |
| `test` | Menambah/memperbaiki unit test | `test(api): tambah uji login` | Tidak ada |
| `style` | Formatting, whitespace, semicolon | `style: format dengan prettier` | Tidak ada |
| `build` | Sistem build / dependency eksternal | `build: upgrade webpack ke v5` | Tidak ada |
| `ci` | Konfigurasi CI/CD pipeline | `ci: tambah job lint` | Tidak ada |
| `chore` | Update build, package dependency, dll | `chore: update lodash version` | Tidak ada |

> **Catatan:** Script `workflow-vibe-code.sh` v2.0.0 hanya punya 6 tipe di menu interaktif (feat/fix/docs/refactor/test/chore). Tipe lain (`perf`, `revert`, `style`, `build`, `ci`) akan di-handle sebagai `chore` (no version bump). Untuk pakai tipe lain dengan version bump yang sesuai, edit manual `VERSION` setelah commit, atau tunggu Phase B9 yang akan menambahkan semua 11 tipe ke menu script.

---

## 🚨 5. Kebijakan Integritas Kode & Dokumentasi

1. **Integritas Komentar:** Saat mengubah kode, dilarang menghapus komentar, catatan arsitektur, dan docstring yang sudah ada di file tersebut demi kemudahan pembacaan developer lain.
2. **Kepatuhan Pipeline:** Seluruh kode yang didorong ke repositori utama **wajib** lulus pengetesan lokal melalui skrip `./workflow-vibe-code.sh`. Dilarang keras melakukan `git push` manual secara mentah.
