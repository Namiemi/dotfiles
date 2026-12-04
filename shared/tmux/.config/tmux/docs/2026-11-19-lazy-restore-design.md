# Desain: program dimuat per session setelah reboot

## Tujuan
Setelah boot, semua session tetap muncul di daftar. Tetapi program di dalam pane (nvim, opencode, dan program lain di daftar resurrect) baru dijalankan saat session itu pertama kali dibuka. Session lain menunggu sampai dibuka.

## Masalah yang ditemukan
`tmux.service` menyimpan session saat shutdown (`ExecStop=save.sh`). Masalahnya, tmux 3.4 menaruh setiap pane di scope systemd tersendiri, dan scope itu sudah dimatikan saat penyimpanan berjalan. Akibatnya simpanan berisi data rusak (program tercatat sebagai PID), dan simpanan itu ditandai sebagai `last`.

## Keputusan
- Hapus `ExecStop=save.sh` dari `tmux.service`. Auto-save continuum dijalankan setiap 5 menit (`@continuum-save-interval '5'`).
- `~/.config/tmux/scripts/lazy-restore.sh` dipanggil dari hook resurrect dan hook tmux:
  - `pre-restore-pane-processes` -> `stash`: pakai fungsi pencocokan resurrect sendiri untuk menghitung perintah pulih tiap pane, lalu simpan di opsi pane `@lazy_cmd`. Field asli dari file simpanan disimpan di `@lazy_name`/`@lazy_full`. Setelah itu `@resurrect-processes` diubah sementara menjadi `false`.
  - `post-restore-all` -> `unstash`: kembalikan `@resurrect-processes` ke nilai sebelumnya.
  - `client-attached` / `client-session-changed` -> `run <session_id>`: jalankan `@lazy_cmd` di pane-pane session itu, lalu hapus tandanya.
  - `post-save-layout` -> `fixsave <file>`: untuk pane yang belum dibuka, tulis field 10/11 asli kembali ke file simpanan, supaya program tidak hilang dari simpanan berikutnya.
- Daftar program tidak berubah (yazi tidak ditambahkan, sesuai permintaan).

## Pendekatan yang ditolak
- File simpanan per session: harus menulis ulang cara simpan resurrect.
- Menunda seluruh pemulihan: daftar session jadi kosong lagi setelah boot.
