# Simulasi Tabungan dan Deposito

- **Nama:** I Kadek Ryanaldo
- **NIM:** 2401020094
- **Mata kuliah:** Pemrograman Mobile (IF23P1903), TI PAGI3
- **Judul aplikasi:** Simulasi Tabungan dan Deposito

Aplikasi kalkulator latihan untuk menghitung pertumbuhan tabungan dengan bunga
majemuk dan hasil deposito (dengan pajak bunga).

## Fitur
1. Simulasi tabungan (saldo awal, setoran bulanan, bunga per tahun, lama).
2. Tabel pertumbuhan per bulan.
3. Simulasi deposito dengan pajak bunga 20%.
4. Hitung lama waktu untuk mencapai target (layar khusus + target opsional per simulasi).
5. Simpan (CRUD) dan bandingkan hingga 3 simulasi.
6. Bonus: grafik pertumbuhan saldo.

## Aturan bisnis (`lib/services/finance_calculator.dart`)
- Tiap akhir bulan: bunga = saldo x bunga per tahun / 12, lalu setoran bulanan ditambahkan.
- Saldo dibulatkan ke rupiah terdekat setiap bulan (half-even; tepat .5 dibulatkan ke genap).
  Pembulatan ini yang menghasilkan contoh uji Rp12.335.562.
- Pajak bunga deposito 20% (`depositTaxPercent`).
- Lama mencapai target = jumlah bulan sampai saldo >= target.

## Struktur
```
lib/
├── main.dart
├── models/simulation.dart            # model + toMap/fromMap
├── services/finance_calculator.dart  # aturan bisnis (Dart murni)
├── services/validators.dart          # validasi & parsing form
├── services/simulation_storage.dart  # shared_preferences (JSON)
├── providers/simulation_provider.dart# state management (Provider)
├── screens/                          # home, form, detail, target, compare
├── widgets/                          # kartu, tabel, grafik, state views
└── utils/formatters.dart
test/                                 # 15 unit test + 1 widget test
```

## Cara menjalankan
```bash
# di dalam folder proyek ini, buat folder platform (android/ios) sekali saja:
flutter create --org id.ac.kampus --project-name simulasi_tabungan .
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

## Screenshot
Tambahkan minimal 4 screenshot di folder `screenshots/` lalu tampilkan di sini:
`![Beranda](screenshots/beranda.png)`, `![Form](screenshots/form.png)`,
`![Hasil](screenshots/hasil.png)`, `![Bandingkan](screenshots/bandingkan.png)`.
