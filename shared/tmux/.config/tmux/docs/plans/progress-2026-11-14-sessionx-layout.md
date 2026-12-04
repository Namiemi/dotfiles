# SDD ledger — plan: /home/abhisava/.config/tmux/docs/plans/2026-11-14-sessionx-layout.md
Ruling: no git repo — ledger as plain file, backups (~/.tmux.conf.bak-20261114) replace commits, task-start/task-done scripts not used — cost if wrong: no diff history beyond the backup.
Pre-flight: Task 2 consumes Task 1's test CLI (--session, --cols, SXTEST_RELOAD) — consistent.
Task 1: Ruling: python3-venv not installed — pyte installed with `pip --target /tmp/opencode/pylib`, run with PYTHONPATH — cost if wrong: none, throwaway.
Task 1: Ruling: test gets `--other NAME` (focused session) — sessionx focuses the *previous* session first, so the preview label shows that one, not the attached one; space-in-name case tested via `--other 'my proj'` — cost if wrong: attached-session label path untested.
Task 1: Ruling: test strips DCS (synchronized output) from the whole raw stream before rendering, and asserts the prompt icon is visible — pyte printed "=2s" over the prompt, which hid a real bug (icon lost when writing config) — cost if wrong: none.
Task 1: complete (RED: 6 layout assertions failed on old config)
Task 2: Ruling: rename test recreated as /tmp/opencode/sessionx-rename-test.py (old one was cleaned from /tmp); statusbar/clipboard re-check done as live-vs-fresh option comparison + grep of the clipboard patch instead of the deleted scripts — cost if wrong: status bar rendering not re-rendered pixel-wise.
Task 2: Ruling: hint shown as border label on the outer frame's bottom line (approved in chat); gutter "▌" on the focused row kept as selection marker — cost if wrong: cosmetic.
Final review: subagent anthropic/claude-opus-5-5 — 0 Critical, 3 Important, 3 Minor.
Final: fixed I1 (numeric session "1" resolved as window 1) — layout test --session 0 --other 1, RED (old label cmd) → GREEN; label now `grep -Fxq` exact session then `display -t {}:`.
Final: fixed I2 (empty label in path modes, tmux display returns 0 on unknown target) — ctrl-x assertion RED → GREEN; non-session lines echoed as-is.
Final: fixed I3 (bare "?" in hint globbed by unquoted eval in sessionx.sh:151) — start dir with file "x", RED → GREEN; space after "?" is now U+00A0.
Final: Ruling: my earlier test assumption "sessionx focuses the previous session" was wrong — it focuses the alphabetically last name (sorted list reversed by --tac); test cases chosen accordingly — cost if wrong: none, label follows focus either way.
Final: minor (deferred): "? bantuan" is inaccurate — "?" toggles preview, and the other mode keys (ctrl-w/x/e/y/t/b) are no longer listed anywhere.
Final: minor (deferred): below ~80 columns the hint overflows and the list column truncates long names (e.g. PPK-Firebase-Google).
Final: minor (deferred): legacy-fzf-support on drops "Current session" label; fzf-builtin-tmux on ignores FZF_TMUX_OPTS (unused).
Final suite: layout default / 0+1 / 'my proj' / cols100 / reload → PASS, rename → PASS, live == fresh.
Task 2: complete (tests: layout default/space/reload/cols100 → PASS; rename → PASS; live == fresh options; 0 errors)
