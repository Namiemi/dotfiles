# i3 cheat sheet (Super = mod)

## Yang paling sering
| Tombol | Aksi |
|---|---|
| `Super+Space` / `Super+d` | Rofi (launcher) |
| `Super+Enter` | Terminal baru (kitty) |
| `Super+b` | Jendela Firefox BARU di workspace ini |
| `Super+Ctrl+b` | Tarik Firefox yang sedang jalan ke workspace ini (buka kalau belum ada) |
| `Super+Shift+b` | Lompat ke workspace tempat Firefox berada |
| `Super+n` | Lompat ke kitty |
| `Super+h/j/k/l` | Pindah fokus kiri/bawah/atas/kanan |
| `Super+Shift+h/j/k/l` | Pindahkan jendela |
| `Super+q` | Tutup jendela (`Alt+F4` juga masih bisa) |
| `Super+1..0` | Ke workspace 1..10 |
| `Super+Shift+1..0` | Kirim jendela ke workspace itu (dan ikut pindah) |
| `Super+Tab` | Bolak-balik ke workspace sebelumnya |
| `Super+Alt+h/l` atau `Ctrl+Alt+Left/Right` | Workspace sebelumnya/berikutnya (1-6, berputar) |
| `Super+Alt+Shift+h/l` | Bawa jendela ke workspace sebelah |

## Tata letak
Semua tombol di bawah memunculkan notifikasi berisi hasilnya (mode apa, ON/OFF).

| Tombol | Aksi |
|---|---|
| `Super+v` | Jendela berikutnya muncul di kanan |
| `Super+g` | Jendela berikutnya muncul di bawah |
| `Super+x` | Tukar grup antara kiri-kanan dan atas-bawah (juga keluar dari tab/stacking) |
| `Super+Shift+x` | Auto split ON/OFF (jendela baru otomatis ikut sisi panjang) |
| `Super+w` | Mode tab: satu jendela tampil, sisanya jadi tab |
| `Super+s` | Mode stacking: seperti tab, tapi judulnya berbaris ke bawah |
| `Super+f` | Fullscreen ON/OFF |
| `Super+z` lalu `h/j/k/l` | Resize: geser batas jendela ke kiri/bawah/atas/kanan, di sisi mana pun jendelanya (`=` jadi 50:50, `Esc` selesai). Notifikasi tetap tampil selama mode resize |
| `Super+Shift+Space` | Floating ON/OFF |
| `Super+t` | Pindah fokus antara floating dan tiling |
| `Super+a` | Fokus ke grup (perintah berikutnya berlaku untuk seluruh grup) |
| `Super+Shift+-` / `Super+-` | Simpan ke / ambil dari scratchpad |
| `Super` + drag mouse | Geser jendela floating |

## Lain-lain
| Tombol | Aksi |
|---|---|
| `Super+e` | Thunar |
| `Super+i` | Settings (i3mod) |
| `Super+Shift+s` | Flameshot (pilih area) |
| `Super+Shift+a` | OCR code |
| `Super+Shift+d` | OCR Text tools (jendela: edit, bahasa, layout, QR) |
| `Super+Escape` | Kunci layar |
| `Super+Shift+e` | Power menu |
| `Super+Shift+c` | Reload config i3 |
| `Super+Shift+r` | Restart i3 (jendela tetap) |

## Alur React
1. `Super+1`, `Super+Enter`, buka nvim.
2. `Super+b`: jendela Firefox baru muncul di sebelah kanan nvim.
3. `Super+h` / `Super+l` untuk berpindah fokus. Tidak perlu Alt+Tab lagi.
