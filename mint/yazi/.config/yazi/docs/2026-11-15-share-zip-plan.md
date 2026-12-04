# share-zip + compress.yazi Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `c a` in yazi zips the selection for sending (one press, junk skipped); `c A` opens compress.yazi for anything else.

**Architecture:** The zipping logic lives in a bash script `~/.local/bin/share-zip` so it can be tested directly. A thin async yazi plugin `share-zip.yazi` collects the selected/hovered paths, runs the script, and turns its output into notifications. compress.yazi is installed unmodified with `ya pkg`.

**Tech Stack:** bash, Info-ZIP `zip` 3.0 (`/usr/bin/zip`), `unzip` for verification, yazi 26.9.1 Lua plugin API (snap), tmux for end-to-end tests.

**Spec:** `~/.config/yazi/docs/2026-11-15-share-zip-design.md`

## Global Constraints

- Junk skipped at any depth inside a selected item: `node_modules`, `.git`, `__pycache__`, `.venv`, `.expo`, `.DS_Store`. `dist` and `build` are kept.
- Naming: one item → `<item name>.zip` (file `report.pdf` → `report.pdf.zip`); several → `<output folder name>.zip`. Collision → `<base>_1.zip`, `<base>_2.zip`, … Never overwrite.
- Archive is written in the current yazi folder; each item keeps its own top-level entry inside the zip.
- No half-written `.zip` is ever left behind (temp name, renamed at the end).
- Not a git repo: no commits. Back up `keymap.toml` before editing it.
- Tests never touch real tmux sessions: use `tmux -L <name>` and kill only that server.
- yazi is a snap: anything it launches gets `/snap/yazi/*/…` first on PATH (the snap ships `7zz` and a broken `magick`). Scripts strip those dirs like `~/.local/bin/desnap` does.

## Review Focus

1. **Snap PATH shadowing** — run from yazi, `zip` and `7z` must resolve to `/usr/bin`. Task 1 test runs the script with the snap dirs prepended to PATH; Task 3 checks a `.7z` from `c A` was made by `/usr/bin/7z`.
2. **Selection spanning two folders** — items from different parents must all land in the zip under their own names. Task 1 test.
3. **Awkward names** — spaces, apostrophe, unicode, a leading `-`. Task 1 test.
4. **Unreadable file inside a folder** — `zip` exits 18 but writes the archive. Expected: keep the zip, report "some files could not be read". Task 1 test.
5. **Hovering an existing `.zip` / name collision** — `Tugas.zip` exists, pressing `c a` on `Tugas` gives `Tugas_1.zip`; hovering `a.zip` gives `a.zip.zip`. Task 1 test.

---

### Task 1: `share-zip` script

**Files:**
- Create: `~/.local/bin/share-zip`
- Test: `~/.config/yazi/tests/share-zip.test.sh`

**Interfaces:**
- Produces: `share-zip <outdir> <item>...` (absolute paths).
  - Success (exit 0): stdout lines `archive=<absolute path>`, `size=<bytes>`, `skipped=<comma list of junk names found, or empty>`, `unreadable=<0|1>`.
  - Failure (exit 1): one-line reason on stderr, no files left in `<outdir>`.

- [ ] **Step 1: Write the failing test** — a bash script with `check NAME COND` helper that prints PASS/FAIL and exits non-zero on any FAIL. Fixtures under `mktemp -d`. Cases (verify with `unzip -Z1`):
  - `single_folder`: `Tugas/{a.txt,sub/b.txt}` → `archive=…/Tugas.zip`; entries include `Tugas/a.txt`, `Tugas/sub/b.txt`.
  - `junk_skipped`: `proj/{main.js,node_modules/x/y.js,.git/HEAD,src/__pycache__/m.pyc,.venv/bin/p,.expo/s,.DS_Store,dist/app.apk,build/out.pdf}` → no entry contains `node_modules`, `.git/`, `__pycache__`, `.venv`, `.expo`, `.DS_Store`; `proj/dist/app.apk` and `proj/build/out.pdf` present; `skipped=` lists each of the six names (order-free).
  - `single_file`: `report.pdf` → `report.pdf.zip` containing `report.pdf`.
  - `multi_selection`: items `out/x.txt` and `out/y` (outdir `out`) → `out.zip`.
  - `two_parents`: `p1/a.txt`, `p2/b` into outdir `p1` → zip has `a.txt` and `b/…`.
  - `collision`: `Tugas.zip` pre-exists → `Tugas_1.zip`; again → `Tugas_2.zip`; original unchanged (same checksum).
  - `zip_of_zip`: hovering `a.zip` → `a.zip.zip`.
  - `awkward_names`: `it's a dir`, `Tugas Ölçü 日本`, `-dash` → each zips and lists correctly.
  - `unreadable`: folder with a `chmod 000` file → exit 0, `unreadable=1`, zip exists with the readable files.
  - `no_partial`: outdir read-only → exit 1, stderr non-empty, no `*.zip*` files in outdir.
  - `snap_path`: run with `PATH=/snap/yazi/current/usr/bin:/snap/yazi/current/bin:$PATH` → succeeds (archive valid per `unzip -t`).
  - `no_args`: no items → exit 1.

- [ ] **Step 2: Run it, confirm it fails** — `bash ~/.config/yazi/tests/share-zip.test.sh` → FAIL (script missing).

- [ ] **Step 3: Implement `share-zip`.** Strip `/snap/<name>/<rev>/…` dirs from PATH (same regex as `~/.local/bin/desnap`). Pick the name, append `_N` until free. Detect skipped names with one `find` over the items. Write to `<outdir>/.<name>.partial.<pid>` with a `trap` that deletes it on any exit before the final `mv -n`. For each distinct parent dir, `cd` there and run `zip -r -q <tmp> -- <basenames> -x '*/node_modules/*' '*/.git/*' '*/__pycache__/*' '*/.venv/*' '*/.expo/*' '*/.DS_Store'`; exit 18 sets `unreadable=1`, any other non-zero fails. `size` from `stat -c %s`.

- [ ] **Step 4: Run the test, confirm all PASS.**

### Task 2: `share-zip.yazi` plugin on `c a`

**Files:**
- Create: `~/.config/yazi/plugins/share-zip.yazi/main.lua`
- Modify: `~/.config/yazi/keymap.toml` (append binding; backup first)
- Test: `~/.config/yazi/tests/share-zip.e2e.sh`

**Interfaces:**
- Consumes: Task 1's `share-zip` CLI and its `key=value` output.
- Produces: keybinding `["c","a"]` → `plugin share-zip`.

- [ ] **Step 1: Write the failing e2e test** — starts yazi with the real config in `tmux -L sharezip-e2e` (`XDG_STATE_HOME`/`XDG_DATA_HOME` pointed at the fixture dir) inside a fixture folder, then:
  - hover `Tugas`, send `c a` → within 5 s `Tugas.zip` exists and the pane shows a notification containing `Tugas.zip`.
  - select two files with `<Space>`, `c a` → `<fixture folder name>.zip` containing both.
  - hover `proj` (with `node_modules`) → notification text contains `node_modules`.
  - kill only the `-L sharezip-e2e` server.

- [ ] **Step 2: Run it, confirm it fails** (no binding yet).

- [ ] **Step 3: Implement the plugin.** Async entry. `ya.sync` block returns selected URLs as strings (or the hovered one) plus `cx.active.current.cwd`. Nothing → `ya.notify` warn "Nothing to zip". Show an info notification `Zipping <name>…` then run `Command(os.getenv("HOME").."/.local/bin/share-zip")` with the args and `:output()`. Success notification title `Zipped`, body `<archive basename> · <ya.readable_size(size)>`, plus a line `skipped <list>` when non-empty and `some files could not be read` when `unreadable=1` (level `warn` then). Failure → level `error` with stderr. Add the keymap entry with desc `Zip for sending (skips node_modules, .git…)`.

- [ ] **Step 4: Run the e2e test, confirm all PASS.**

### Task 3: compress.yazi on `c A`

**Files:**
- Modify: `~/.config/yazi/package.toml` (via `ya pkg add KKV9/compress`), `~/.config/yazi/keymap.toml`
- Test: extend `~/.config/yazi/tests/share-zip.e2e.sh`

**Interfaces:**
- Produces: keybinding `["c","A"]` → `plugin compress`, desc `Archive (choose name/format)`.

- [ ] **Step 1: Add e2e cases** — hover `Tugas`, `c A`, type `Tugas.7z`, Enter → `Tugas.7z` exists and `7z l` lists `Tugas/…`; `c A` then Enter on empty name → `Tugas.zip` (or `_1` if present). Check which binary compress.yazi would pick: with yazi's real PATH (read from `/proc/<yazi pid>/environ`), `command -v 7z` must be `/usr/bin/7z` (compress.yazi tries `7z` before the snap's `7zz`).
- [ ] **Step 2: Run, confirm the new cases fail.**
- [ ] **Step 3: `ya pkg add KKV9/compress`, verify the installed `main.lua` matches upstream `80e5268`, add the binding.**
- [ ] **Step 4: Run the full e2e test, confirm all PASS; confirm `tmux ls` on the default server is unchanged.**
