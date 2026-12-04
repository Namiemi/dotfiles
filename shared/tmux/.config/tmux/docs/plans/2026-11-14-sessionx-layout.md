# Sessionx Layout "Sidebar" Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ubah tampilan popup sessionx menjadi layout "A versi 2" (pencarian + daftar di kiri, preview di kanan, hint di garis bawah bingkai) hanya lewat `~/.tmux.conf`.

**Architecture:** Semua perubahan berupa opsi `@sessionx-*` di `~/.tmux.conf`. Tampilan diatur lewat `@sessionx-additional-options` (opsi fzf 0.74). Header dan label bawaan plugin ditimpa lewat bind `start:` dan `focus:`. File plugin tidak disentuh. Tes membuka popup sungguhan di server tmux uji, lalu membaca layarnya dengan emulator terminal `pyte`.

**Tech Stack:** tmux 3.4, fzf 0.74.4 (`~/.local/bin/fzf`), tmux-sessionx `8df6df5` (sudah ditambal rename), Python 3.12 + pyte (venv sekali pakai di `/tmp/opencode/venv`).

**Spec:** `~/.config/tmux/docs/2026-11-14-sessionx-layout-design.md`

## Global Constraints

- Hanya `~/.tmux.conf` yang diubah. Jangan ubah file di `~/.tmux/plugins/`.
- Warna catppuccin mocha: border `#45475a`, input border/label `#cba6f7`, preview label `#89b4fa`, teks `#cdd6f4`, redup `#6c7086`, sorotan baris `#313244`, latar `#1e1e2e`.
- Teks hint persis: `enter buka · ctrl-r rename · alt-⌫ hapus · ? bantuan`.
- Label input persis: ` sessions `. Label preview: `<session> · <window_name>`.
- Ukuran popup tetap `75%` x `85%` (`@sessionx-window-width`/`-height` yang sudah ada).
- Bukan git repo: sebelum mengubah, backup ke `~/.tmux.conf.bak-20261114`.

## Review Focus

- Nama session dengan spasi atau titik (mis. `my proj`): label preview tetap benar, tidak memecah perintah. Dites di Task 2.
- Tombol mode lain (`ctrl-w` daftar window, `ctrl-x` config, `ctrl-y` zoxide, `ctrl-b` kembali) tetap berfungsi setelah `--style full`. Dites di Task 2.
- Rename (`ctrl-r`) tetap lulus setelah layout baru, karena prompt `New name:` sekarang muncul di popup tanpa border tmux. Dites di Task 2.
- Terminal sempit (popup < 80 kolom): preview 64% tidak boleh membuat daftar tak terbaca. Dicek manual sekali di Task 2 (lebar 100 kolom).
- Reload konfigurasi (`Alt+w` lalu `R`) di server yang sudah berjalan menghasilkan tampilan sama dengan server baru. Dites di Task 2.

---

### Task 1: Alat tes tampilan sessionx

**Files:**
- Create: `/tmp/opencode/venv/` (venv + `pip install pyte`)
- Create: `/tmp/opencode/sessionx-layout-test.py`

**Interfaces:**
- Produces: `python3 sessionx-layout-test.py [--session NAME] [--cols N]`. Mencetak layar popup sebagai teks dan menjalankan assertion. Exit 0 kalau PASS. Variabel lingkungan `SXTEST_RELOAD=1` berarti start server dengan konfigurasi lama (`~/.tmux.conf.bak-20261114`), lalu `source-file ~/.tmux.conf` sebelum membuka popup.

- [ ] **Step 1: Buat venv dan pasang pyte**

Run: `python3 -m venv /tmp/opencode/venv && /tmp/opencode/venv/bin/pip install -q pyte`
Expected: `import pyte` berhasil dengan `/tmp/opencode/venv/bin/python`.

- [ ] **Step 2: Tulis tes**

Pola sama dengan `/tmp/opencode/sessionx-rename-test.py`: socket `-L sxlayout`, session `alpha` dan `beta` (atau `--session`), attach lewat `pty.fork` dengan `TERM=xterm-kitty`, ukuran 45x160 (atau `--cols`). Kirim `\x1bw` lalu `o`, tunggu 3 detik, salurkan semua output ke `pyte.Screen`. Assertion:

```python
assert "sessions" in top_border_line_of_left_input_box          # label input
assert re.search(r"\d+/\d+", input_line)                         # info inline-right
assert "alpha · " in preview_top_border                          # label preview
assert "enter buka · ctrl-r rename · alt-⌫ hapus · ? bantuan" in bottom_border_line
assert "Current session" not in screen_text
assert "󰿄" not in screen_text                                    # header ikon bawaan hilang
assert preview_box_left_col > input_box_right_col                # preview di kanan
assert input_line_row < first_session_row                        # pencarian di atas daftar
```

Cari baris dan kolom dengan mencari karakter sudut `╭` `╰` dan teks label di `screen.display`. Cetak `screen.display` sebelum assertion supaya kegagalan mudah dibaca.

- [ ] **Step 3: Jalankan, pastikan GAGAL pada konfigurasi sekarang**

Run: `/tmp/opencode/venv/bin/python /tmp/opencode/sessionx-layout-test.py`
Expected: FAIL di assertion label `sessions` atau `Current session`.

### Task 2: Opsi sessionx di `~/.tmux.conf`

**Files:**
- Modify: `~/.tmux.conf`, blok `@sessionx-*` (setelah `set -g @sessionx-filter-current 'false'`)

**Interfaces:**
- Consumes: tes dari Task 1, `/tmp/opencode/sessionx-rename-test2.py`.

- [ ] **Step 1: Backup** `cp -p ~/.tmux.conf ~/.tmux.conf.bak-20261114`

- [ ] **Step 2: Tambahkan opsi**

- `@sessionx-layout 'reverse'`, `@sessionx-preview-location 'right'`, `@sessionx-preview-ratio '64%'`, `@sessionx-pointer ' '`, `@sessionx-prompt '  '`
- `@sessionx-fzf-builtin-tmux 'on'`, `@sessionx-legacy-fzf-support 'on'`
- `@sessionx-additional-options`: `--style full --border rounded --input-border rounded --list-border rounded --preview-border rounded --input-label ' sessions ' --info inline-right --highlight-line --no-scrollbar`, `--border-label` berisi teks hint dengan `--border-label-pos 0:bottom`, `--bind 'start:change-header()'`, `--bind 'focus:transform-preview-label:…'` yang mencetak `<session> · <window_name>` lewat `tmux display -p -t {} '#S · #W' 2>/dev/null || echo {}`. Pakai `{}` (satu baris utuh, dikutip oleh fzf), bukan `{1}`, karena `{1}` memotong nama session yang mengandung spasi. Fallback `echo {}` dipakai untuk baris mode lain, seperti `alpha:1 zsh` di mode window., serta `--color` dengan nilai catppuccin dari Global Constraints (`bg`, `bg+`, `fg`, `fg+`, `border`, `input-border`, `input-label`, `preview-label`, `label`, `info`, `prompt`, `hl`, `hl+`, `pointer`).

Opsi ini di-`eval` ke array bash oleh plugin. Jadi kutip setiap argumen dengan kutip tunggal, dan jangan pakai `$` (lihat komentar di tambalan rename).

- [ ] **Step 3: Jalankan tes layout** → PASS
- [ ] **Step 4: Review Focus**
  - `--session 'my proj'` → PASS, label `my proj · zsh`.
  - `SXTEST_RELOAD=1` → PASS.
  - `--cols 100` → cetak layar, pastikan nama session masih terbaca.
  - `/tmp/opencode/sessionx-rename-test2.py` → PASS.
  - Mode lain: kirim `ctrl-w`, pastikan daftar berisi `alpha:1`. Kirim `ctrl-b`, daftar kembali ke session. Cukup sebagai tambahan sementara di skrip tes.
- [ ] **Step 5: Terapkan ke server Anda** `tmux source-file ~/.tmux.conf`, lalu ulangi tes status bar (`statusbar-test.py`) dan clipboard (`clip-test.sh`) untuk memastikan tidak ada yang rusak.
