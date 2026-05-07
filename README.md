# Kalkulator Kredit

Aplikasi web kalkulator kredit statis berbasis HTML + JavaScript hasil kompilasi Dart.

## File penting

- `kalkulator-kredit.html` — halaman utama web
- `main.js` — JavaScript yang digunakan oleh halaman
- `main.dart` — sumber Dart (opsional, tidak diperlukan untuk deploy statis)
- `vercel.json` — konfigurasi Vercel agar `kalkulator-kredit.html` menjadi halaman utama

## Deploy ke Vercel

1. Buat repository GitHub dan push semua file ke repo tersebut.
2. Buka Vercel, lalu pilih `Import Project`.
3. Hubungkan akun GitHub dan pilih repository.
4. Deploy.

Vercel akan menayangkan `kalkulator-kredit.html` sebagai root melalui `vercel.json`.

## Akses setelah deploy

Buka URL yang disediakan Vercel.

> Jika kamu ingin melihat langsung di localhost sebelum deploy, jalankan server dari folder ini, misalnya:
> 
> ```bash
> python -m http.server 8000
> ```
> 
> lalu buka `http://127.0.0.1:8000/kalkulator-kredit.html`.
