CHAOS ZERO REVIVAL v0.3 — Roguelike Deckbuilder (Godot 4.3) — ANDROID & OFFLINE
================================================================================

Game fan-made dengan nama, angka, karakter, dan tampilan buatan sendiri (placeholder
digambar lewat kode). Tidak memakai aset/kode game resmi. 100% offline: tidak ada
server, izin INTERNET dimatikan, semua progres disimpan lokal di perangkat.

GAMEPLAY (terinspirasi genre/gaya Chaos Zero Nightmare)
- Pilih 1 dari 3 karakter (Kael / Lyra / Nox), masing-masing deck awal + skill EGO unik.
- Tiap giliran: 3 Energi, 5 kartu. Ketuk kartu = pilih, ketuk lagi = main (serangan: ketuk musuh).
- Musuh menampilkan INTENT (aksi berikutnya). Status: Strength, Vulnerable, Weak, Burn, Duri, dll.
- Gauge CHAOS terisi saat main kartu/kena damage; penuh = pakai skill EGO.
- Peta 13 lantai/chapter: Battle, Elite, Event, Toko, Rest (pulih/upgrade/hapus), Harta, Boss.
- 40 kartu, 10 relik, 5 event, 11 musuh (termasuk elite & boss The Hollow Regent).
- Setelah boss: lanjut Chapter berikutnya (musuh makin kuat) atau akhiri run.
- Autosave tiap kembali ke peta; tombol LANJUTKAN di menu. Tombol Back Android = menu jeda.
- Musik & SFX dibuat prosedural lewat kode (tanpa file audio, APK kecil).


CARA TERCEPAT: BUILD APK TANPA PC (via GitHub, gratis)
1. Buat akun & repository baru di github.com (bisa dari browser HP, pilih "Desktop site").
2. Upload SELURUH isi folder ChaosZeroRevival (termasuk folder tersembunyi .github).
3. Buka tab Actions > "Build Android APK" > Run workflow. Tunggu +/- 10 menit.
4. Buka hasil run > bagian Artifacts > unduh "ChaosZeroRevival-apk" (zip) > ekstrak > install APK
   (izinkan "install dari sumber tidak dikenal"). APK debug-signed, langsung bisa dipasang.
(Workflow ini belum pernah dijalankan oleh pembuatnya; jika ada langkah yang gagal, kirim log-nya.)

RINGAN UNTUK HP BIASA (v0.3)
- Default 30 FPS (bisa 60 di Pengaturan), mode hemat daya, renderer GL Compatibility.
- Musik dibuat di thread latar (tanpa lag saat start), tanpa file audio/gambar: APK kecil.
- Hanya arsitektur arm64 (HP 64-bit, semua HP Android modern). Untuk HP 32-bit lama,
  ubah architectures/armeabi-v7a=true di export_presets.cfg.

CARA MEMAINKAN DI KOMPUTER
1. Install Godot 4.3+ (versi standar, bukan .NET): https://godotengine.org
2. Import -> pilih project.godot -> Import & Edit -> tekan F5.

CARA MEMBUAT APK ANDROID
1. Godot: Editor > Manage Export Templates > Download and Install (untuk versi Godot Anda).
2. Pasang JDK 17 dan Android SDK (cmdline-tools, platform-tools, build-tools 34.0.0,
   platforms;android-34, cmake;3.10.2.4988404, NDK 23.2.8568313).
   Cara mudah: install Android Studio, buka SDK Manager, centang paket di atas.
3. Editor > Editor Settings > Export > Android: isi Android SDK Path, Java SDK Path,
   dan Debug Keystore (buat sekali dengan:
   atau gunakan perintah ini:
   keytool -genkey -v -keystore debug.keystore -storepass android -alias androiddebugkey
   -keypass android -keyalg RSA -keysize 2048 -validity 9999 -dname "CN=Android Debug,O=Android,C=US")
4. Project > Export... > preset "Android" (sudah disiapkan di export_presets.cfg).
   Klik "Export Project" (APK) -> hasil: build/ChaosZeroRevival.apk. Salin ke HP & install
   (izinkan "install dari sumber tidak dikenal").
   Atau sambungkan HP (USB debugging) lalu klik ikon Android "Run on device" di kanan atas editor.
5. Untuk rilis Play Store: buat release keystore sendiri, isi di preset, lalu export AAB
   (aktifkan "Use Gradle Build" + install Android Build Template).

CATATAN
- Orientasi: landscape sensor. Resolusi dasar 1920x1080, layout melebar otomatis (rasio 16:9 s/d 21:9).
- Renderer: GL Compatibility (paling kompatibel untuk HP lama).
- Keluar di tengah battle membatalkan battle itu; Lanjutkan mengembalikan ke peta di titik simpan terakhir.
- Folder tools/ hanya untuk uji otomatis pengembang (tidak ikut ter-export).
- Uji yang sudah dijalankan (Godot 4.3 headless): bot memainkan 45 battle (3 karakter x semua
  musuh/elite/boss), muat semua scene, simpan/muat save. Belum diuji langsung di perangkat Android
  fisik dan APK belum dibangun di sini (butuh Android SDK + export template).

STRUKTUR
Scripts/Core    : game_data (kartu/musuh/relik), game_state (run, save), sfx (audio kode)
Scripts/Battle  : battle.gd (logika & UI battle), combatant.gd
Scripts/Map, Run, Menu, MainMenu, UI : peta, reward/toko/rest/event/hasil, menu, UI kit
Menambah kartu: edit konstanta CARDS di Scripts/Core/game_data.gd (teks kartu dibuat otomatis).
