# Desain: tampilan baru sessionx (layout "Sidebar")

## Tujuan

Popup sessionx (`Alt+w` lalu `o`) terasa berantakan: preview menumpuk di atas, ada deretan ikon tombol yang sulit dibaca, ada kotak di dalam kotak, dan labelnya rusak (`Current session: ""`). Yang diinginkan adalah layout "A versi 2" dari mockup:

- Kolom kiri: kotak pencarian berlabel **sessions** (bingkai ungu, dengan hitungan `5/5` di dalam baris pencarian), dan di bawahnya daftar session yang hanya berisi nama.
- Kanan: preview besar berlabel `nama-session · nama-window`.
- Baris hint pendek **di dalam** popup: `enter buka · ctrl-r rename · alt-⌫ hapus · ? bantuan`.
- Warna catppuccin mocha, sama dengan status bar.

**Bukan tujuan:** mengubah fungsi sessionx, termasuk tombol, mode zoxide/config/window/tree, dan rename yang baru diperbaiki.
**Gagal kalau:** ada fungsi sessionx yang rusak, atau tampilan kembali seperti semula setelah plugin di-update.

## Pendekatan

1. **Hanya lewat pengaturan di `~/.tmux.conf` (dipilih).** Bertahan saat plugin di-update. Satu-satunya yang dikorbankan adalah titik `●` di session aktif, dan itu sudah disetujui.
2. Mengubah file plugin. Ditolak karena menambah perubahan yang hilang saat update.
3. Membuat pemilih session sendiri. Ditolak karena mode tambahan sessionx ikut hilang.

## Cara membuatnya (semua di `~/.tmux.conf`)

- `@sessionx-layout 'reverse'`: kotak pencarian di atas daftar.
- `@sessionx-preview-location 'right'`, `@sessionx-preview-ratio '64%'`: preview di kanan dengan tinggi penuh.
- `@sessionx-additional-options`: `--style full`, bingkai membulat untuk pencarian, daftar, dan preview, `--input-label ' sessions '`, `--info inline-right`, `--highlight-line`, warna catppuccin mocha.
- Deretan ikon tombol bawaan dihapus saat popup terbuka (`start:change-header()`), karena teksnya ditulis langsung di dalam plugin.
- `@sessionx-legacy-fzf-support 'on'`: mematikan label `Current session: ""` dan label preview `[ nama ]` bawaan, lalu menggantinya dengan label sendiri `nama-session · nama-window`.
- `@sessionx-pointer`: diganti spasi. Baris terpilih ditandai sorotan latar, seperti di mockup.

## Keputusan saya (silakan dikoreksi)

- **Posisi baris hint.** fzf tidak bisa membuat baris yang membentang di bawah daftar *dan* preview sekaligus. Hint ditaruh sebagai label di **garis bawah bingkai luar popup**, di tengah. Hint tetap berada di dalam popup dan selebar popup, hanya menempel di garis bingkai, bukan di baris terpisah dengan garis pembatas seperti di mockup. Pilihan lain: hint di bawah daftar saja (kolom kiri), dengan lebar hanya sepertiga popup.
- **Bingkai luar popup** digambar oleh fzf (`@sessionx-fzf-builtin-tmux 'on'`), bukan oleh tmux, supaya tidak ada kotak di dalam kotak dan label hint bisa ditaruh di garis bawahnya.
- **Ukuran popup** tetap 75% x 85%, sama dengan pengaturan sekarang.

## Cara mengecek

- Buka sessionx di server tmux uji, lalu periksa layout lewat tangkapan layar teks.
- Ulangi tes rename yang sudah ada (`/tmp/opencode/sessionx-rename-test2.py`): harus tetap lulus.
- `ctrl-y`, `ctrl-x`, `ctrl-w`, dan `ctrl-t` tetap berfungsi.
