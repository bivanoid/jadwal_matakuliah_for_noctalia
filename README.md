# Jadwal Matakuliah for Noctalia

Plugin tampilan jadwal matakuliah untuk [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell). Lihat matakuliah yang sedang berlangsung langsung dari bar, dan buka panel untuk melihat jadwal satu minggu penuh.

### Widget pada bar
![Widget bar](Screenshoot/bar.png)

### Panel jadwal mingguan
![Panel jadwal](Screenshoot/panel.png)

## Fitur

1. **Matakuliah aktif secara realtime** — widget pada bar menampilkan matakuliah yang sedang berlangsung sesuai jam saat ini.
2. **Panel jadwal mingguan** — panel yang menampilkan seluruh jadwal kuliah selama satu minggu.

## Berfungsi di

- **Noctalia Shell** (bar widget + panel)

## Struktur Repositori

```
jadwal_matakuliah_for_noctalia/
├── plugin.toml       # Metadata plugin
├── widget.luau       # Widget pada bar (matkul aktif)
├── panel.luau        # Panel jadwal satu minggu
├── schedule.json     # Data jadwal matakuliah
├── translations/     # File terjemahan
└── LICENSE           # Apache-2.0
```

## Instalasi
1. Install noctalia dari website https://noctalia.dev/
2. Jalankan noctalia
3. Clone repositori ini ke direktori plugin Noctalia:

   ```bash
   git clone https://github.com/bivanoid/jadwal_matakuliah_for_noctalia.git \
     ~/.config/noctalia/plugins/jadwal_matakuliah_for_noctalia
   ```

   > Sesuaikan path dengan lokasi direktori plugin pada instalasi Noctalia kamu.

4. Restart Noctalia Shell.
5. Aktifkan plugin lewat pengaturan Noctalia, lalu tambahkan widget ke bar.

## Konfigurasi Jadwal

Jadwal diatur pada berkas `schedule.json`. Edit berkas ini sesuai jadwal kuliahmu, lalu muat ulang Noctalia.

Contoh struktur (sesuaikan dengan format yang dipakai di `schedule.json`):

```json
{
  "senin": [
    {
      "matkul": "Pemrograman Web",
      "mulai": "08:00",
      "selesai": "09:40",
      "ruang": "Lab 2"
    }
  ],
  "selasa": [],
  "rabu": [],
  "kamis": [],
  "jumat": [],
  "sabtu": [],
  "minggu": []
}
```

## Cara Kerja

- **Widget** mengecek waktu sekarang dan mencocokkannya dengan jadwal hari ini. Jika ada matakuliah yang jamnya sedang berjalan, namanya ditampilkan pada bar.
- **Panel** menampilkan seluruh jadwal Senin–Minggu dalam satu tampilan. Klik widget untuk membukanya.

## Terjemahan

Teks antarmuka tersedia melalui folder `translations/`. Untuk menambah bahasa baru, salin salah satu berkas yang ada, lalu terjemahkan isinya.

## Kontribusi

Issue dan pull request sangat diterima. Silakan fork repositori ini, buat branch baru, lalu ajukan pull request.

## Lisensi

Dirilis di bawah lisensi [Apache License 2.0](LICENSE).