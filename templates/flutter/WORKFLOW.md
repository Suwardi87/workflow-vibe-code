# Workflow Pengerjaan

> **WAJIB BACA** setiap sesi sebelum mulai kerja.
> Setiap fitur/perubahan wajib mengikuti 8 langkah di bawah. Jangan loncat langkah.

---

## 8 Langkah Eksekusi

```
[1. Ide] ──► [2. Plan] ──► [3. Review Plan] ──► [4. Review Kedua]
                                                          │
                                                          ▼
[8. Eksekusi Akhir] ◄── [7. Work sesuai Todo] ◄── [6. Buat Todo] ◄── [5. Fix Plan]
```

### 1. Ide
- Kumpulkan kebutuhan fitur/perbaikan dari user.
- Tanya klarifikasi kalau ada yang ambigu.
- Output: deskripsi singkat fitur dalam 1-3 kalimat.

### 2. Plan
- Buat rencana teknis: file apa yang diubah/dibuat, urutan kerja, dependency.
- Tulis plan di chat sebagai poin-poin.

### 3. Review Plan (#1)
- Tinjau plan sendiri: apakah ada yang ketinggalan? Apakah ada risiko?
- Cek konflik dengan arsitektur yang sudah ada (lihat `AGENTS.md`).

### 4. Review Kedua (#2)
- Tinjau ulang plan dari sudut beda: edge case, keamanan, performa.
- Kalau ada masalah di review #1 atau #2, lanjut ke langkah 5.

### 5. Fix Plan
- Revisi plan berdasarkan hasil 2x review.
- Output: plan final yang siap dieksekusi.

### 6. Buat Todo
- Konversi plan final jadi checklist pakai tool `todowrite`.
- Tiap item spesifik dan actionable (bukan "kerja auth", tapi "buat LoginPage widget", "buat AuthService", "register route").

### 7. Work sesuai Todo
- Eksekusi item todo satu per satu.
- Update status todo real-time: `pending` → `in_progress` → `completed`.
- Kalau satu todo tertahan (blocker), tandai + tambah follow-up todo.

### 8. Eksekusi Akhir
- Jalankan `flutter analyze` — harus bersih.
- Laporan hasil dalam tabel markdown (Component / Status / Notes).
- **Update `TODO.md`**: centang yang selesai, tambah task selanjutnya.
- Stage + commit lokal (Conventional Commits, lihat `AGENTS.md`).
- **Pilih branch sesuai jenis kerjaan** (lihat tabel di bawah).
- Beritahu human kalau ada push pending — `main` & `develop` terlindungi.

### Aturan Branch saat Commit/Push

| Jenis kerjaan | Branch target | Contoh |
|---------------|---------------|--------|
| **Fitur baru** | `develop` (atau `feat/<nama>` dari develop) | `feat(auth): tambah login` |
| **Bug fix** | `develop` (atau `fix/<nama>` dari develop) | `fix(laporan): list kosong` |
| **Hotfix darurat production** | `main` (lalu merge back ke `develop`) | `fix(auth): crash login` |

> Jangan push ke `main` untuk fitur baru. Jangan push tanpa konfirmasi human.

---

## Aturan Tambahan

- **Satu fitur per sesi.** Jangan campur fitur berbeda dalam 1 loop workflow.
- **Tiap selesai langkah 8**, wajib update `TODO.md` dengan: apa yang selesai + apa yang jadi next task.
- **Kalau user kasih task baru**, mulai lagi dari langkah 1 (Ide) untuk task itu.
- **Jangan skip review.** 2x review ada untuk mencegah rework saat eksekusi.