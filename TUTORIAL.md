# 📖 Tutorial Lengkap: Alur Kerja Vibe Coding Konsisten & Aman

Tutorial ini menjelaskan langkah demi langkah untuk menjalankan alur kerja pengembangan aplikasi secara konsisten menggunakan ekosistem **Workflow Vibe Code**. Alur kerja ini dirancang untuk memastikan kode selalu stabil sebelum masuk ke VPS produksi.

---

## 🚀 5 Langkah Siklus Pengembangan Konsisten (The Daily Loop)

Untuk menjaga kualitas kode dan menghindari error di VPS, Anda wajib mengikuti 5 langkah ini secara konsisten untuk setiap fitur/perubahan yang dibuat:

```
[ Langkah 1: Rencana ] ──► [ Langkah 2: Coding ] ──► [ Langkah 3: Jalankan Uji ]
                                                             │
        ┌────────────────────────────────────────────────────┘
        ▼
[ Langkah 4: Penanganan ] ──► (Sukses) ──► [ Langkah 5: Rilis / Push ]
```

### 1️⃣ Langkah 1: Desain & Rencana (Describe)
Sebelum mulai menulis kode, jelaskan rencana fitur secara spesifik kepada AI.
* **Aturan Konsisten:** Jangan pernah meminta AI mengerjakan 2 fitur berbeda dalam satu waktu. Fokus pada satu tugas kecil yang spesifik.
* **Contoh:** *"Saya ingin menambahkan validasi nomor telepon maksimal 13 karakter pada modul pembuatan supplier."*

### 2️⃣ Langkah 2: Implementasi (Implement)
Biarkan AI menulis kode perubahan. Setelah AI selesai menulis kode:
* **Tinjau Kode:** Periksa apakah file-file yang diubah sudah sesuai.
* **Jangan langsung Push:** Jangan pernah melakukan `git push` manual atau menggunakan GUI git pada tahap ini.

### 3️⃣ Langkah 3: Uji Coba & Commit Otomatis (Verify)
Jalankan script integrasi di terminal root proyek Anda:
```bash
./workflow-vibe-code.sh
```
Script ini akan memandu Anda secara interaktif:
1. **Membuat Commit Terlebih Dahulu:** Anda akan diminta memasukkan pesan commit. Script akan otomatis melakukan commit lokal.
2. **Auto-Detect Stack:** Script mendeteksi apakah proyek menggunakan Go, Node.js (Vue/React), Python, atau gabungan.
3. **Menjalankan Pengujian Lokal:** Script menjalankan pengetesan (test suite, lint, compile check) langsung di komputer lokal.

### 4️⃣ Langkah 4: Penanganan Hasil Pengujian (Refine / Revert)
Tergantung pada hasil Langkah 3:

* **JIKA PENGUJIAN LULUS (✅):**
  Script akan lanjut menjalankan pemeriksaan keamanan (*security scan*) lokal dan verifikasi kompilasi build akhir.
  
* **JIKA PENGUJIAN GAGAL (❌):**
  Script akan berhenti dan memberi Anda 2 pilihan pemulihan:
  * **Opsi 1 (Revert - Direkomendasikan):** Ketik `1`. Script akan membatalkan commit terakhir secara otomatis (`git reset HEAD~1`). Kode yang Anda tulis tetap aman di editor, tetapi status repositori dikembalikan bersih. Anda dapat meminta AI memperbaiki bug tersebut, lalu ulangi Langkah 3.
  * **Opsi 2 (Keep):** Ketik `2` untuk mempertahankan commit lokal jika Anda ingin memperbaiki bug secara manual secara bertahap.

### 5️⃣ Langkah 5: Rilis & Update VPS (Deploy)
Jika pengujian sukses, script akan bertanya:
`Kirim pembaruan (Push) ke origin 'branch-anda'? (y/n):`
* Ketik **`y`** untuk mengirim kode ke GitHub.
* GitHub Actions akan memvalidasi syntax dalam waktu 10-15 detik.
* Runner di VPS akan langsung melakukan *auto-pull* dan me-restart kontainer Docker secara aman tanpa downtime.

---

## 💡 Aturan Emas Kolaborasi dengan AI (Vibe Coding Best Practices)

Agar workflow ini berjalan konsisten, selalu terapkan aturan ini pada AI Anda:

1. **AI Wajib Melaporkan Hasil:** Setiap kali AI menyelesaikan modifikasi kode, AI harus memberikan ringkasan status dalam bentuk tabel verifikasi.
2. **Jangan Melewati `./workflow-vibe-code.sh`:** AI dilarang menyarankan perintah `git push` mentah. AI harus selalu menyarankan pengujian lokal terlebih dahulu.
3. **Minta Laporan HTML:** Setelah tes sukses, Anda dapat membuka file berikut di browser lokal untuk melihat visualisasi laporan:
   * Tes Fungsional: `reports/test/index.html`
   * Keamanan Backend: `reports/security/backend-security.html`
   * Audit Modul Frontend: `reports/security/frontend-security.html`
4. **🔒 Aturan Mutlak Keamanan (Strict Security Guardrails):**
   Untuk menjaga stabilitas lingkungan produksi perusahaan dan software house, AI dilarang keras mengubah file konfigurasi (`.env`, `docker-compose.yml`, `nginx/*.conf`), dependency packages (`go.mod`, `package.json`), dan file pipeline CI/CD tanpa izin eksplisit dari Anda. AI juga dilarang melemahkan filter keamanan (auth, rate limiting, sanitasi XSS/SQL Injection) atau menghapus komentar penjelasan bawaan. Aturan ini sudah tertanam di file konfigurasi AI (`opencode.json` dan `SESSION_RULES.md`) sehingga otomatis berlaku di setiap sesi tanpa perlu Anda ketik berulang kali.

---

## 🛠️ Panduan Setup Awal untuk Proyek Baru

Setiap kali Anda membuat proyek baru menggunakan perintah `/scaffold <stack> <nama-proyek>`:

1. **Masuk ke folder proyek baru:**
   ```bash
   cd nama-proyek
   ```
2. **Konfigurasi Runner di VPS (Hanya Sekali per VPS):**
   * Jalankan script pembantu untuk memasang dependensi runner:
     ```bash
     bash scripts/setup_runner.sh
     ```
   * Buka GitHub repositori proyek baru Anda, masuk ke **Settings -> Actions -> Runners -> New self-hosted runner**.
   * Salin perintah konfigurasi `./config.sh --url ...` dan jalankan di folder runner VPS Anda.
   * Aktifkan sebagai service latar belakang:
     ```bash
     sudo ./svc.sh install && sudo ./svc.sh start
     ```
3. **Mulai Koding:**
   Anda sekarang dapat mulai koding secara aman dengan alur `./workflow-vibe-code.sh`!

---

## ⚙️ Konfigurasi Project (Opsional tapi Direkomendasikan)

Sebelum mulai koding, sesuaikan branding & path deployment di `config.env`:

```bash
# Edit config.env di root project Anda
nano config.env
```

Field penting:
- `PROJECT_NAME` — nama project untuk banner wizard
- `DEPLOY_PATH` — path deploy di VPS (default: `/opt/frozen-pos`)
- `PROTECTED_BRANCHES` — branch yang butuh konfirmasi push
- `HEALTH_ENDPOINT` — URL health check post-deploy

Untuk override lokal tanpa edit file ter-track:
```bash
cp config.env config.local.env
# Edit config.local.env (di-ignore git)
```
