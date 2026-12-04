# Archiving in yazi: share-zip + compress.yazi

## Why

Archives are mostly `.zip` files sent to friends and colleagues. So the common
case should be one keypress and should never ship regenerable junk (a project
with `node_modules` can go from a few MB to hundreds). Other formats and
passwords are rare but should stay reachable.

## Approaches

1. compress.yazi only: full-featured, but always asks for a name and packs
   everything, junk included.
2. Own "share-zip" plugin only: one press, junk skipped, but no passwords or
   other formats.
3. **Both (picked):** `c a` = share-zip, `c A` = compress.yazi. One press
   for the common case, full options when needed. Costs an extra plugin to
   write and test.

## Behaviour

### `c a`: share-zip (own plugin, `plugins/share-zip.yazi`)

- Works on the selected items, or the hovered one if nothing is selected.
  Folders and plain files both work.
- No questions. The archive goes in the current folder:
  - one item → `<item name>.zip` (a file `report.pdf` → `report.pdf.zip`)
  - several items → `<current folder name>.zip`
- Never overwrites: if the name exists, it uses `_1`, `_2`, … (`folder_1.zip`).
- Inside the zip, each item keeps its own top-level folder (unzipping
  `Tugas.zip` gives `Tugas/…`, not loose files).
- Skipped at any depth: `node_modules`, `.git`, `__pycache__`, `.venv`,
  `.expo`, `.DS_Store`. (Your call: `dist`/`build` are kept.)
- Built to a temp name and renamed when done, so a failed or cancelled zip
  never leaves a half-written `.zip` behind.
- Notification when done: archive name and final size, plus what was skipped
  if anything was (e.g. "skipped node_modules, .git").
- Errors (nothing selected, `zip` failing) show as a warning/error
  notification; nothing is left behind.

### `c A`: compress.yazi (KKV9, installed via `ya pkg`, pinned)

- Its normal flow: asks for a name (Enter = `<name>.zip`), any supported
  format by extension (`.7z`, `.tar.gz`, `.tar.zst`, …).
- Only `c A` is bound, to keep the `c` menu short. Its password and
  compression-level modes can get their own keys later if wanted. (My call.)

## Non-goals

- Extracting (yazi already does this).
- Configurable exclude lists, size warnings, sending/uploading the zip.

## Testing

- Isolated: scratch folders, yazi driven in a **separate tmux server**
  (`tmux -L`) so real sessions are never touched.
- Cases: single folder, single file, multiple selection, name collision,
  junk skipped at nested depth, unicode/space names, `c A` still works.
- Verify zip contents with `unzip -l`, not just existence.
