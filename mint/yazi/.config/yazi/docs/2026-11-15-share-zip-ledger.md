# SDD ledger — plan: /home/abhisava/.config/yazi/docs/2026-11-15-share-zip-plan.md

Ruling: no git repo, so no commits and no git-based helper scripts; ledger kept here — progress survives as files + this ledger — cost if wrong: none beyond losing per-task diffs.
Pre-flight: Task 1 → Task 2 interface (share-zip CLI, key=value stdout) consistent. Task 3 shares only keymap.toml with Task 2 (both append bindings; no conflict).
Task 1: complete (tests: bash ~/.config/yazi/tests/share-zip.test.sh → ALL PASS, 46 checks; mutants "no node_modules exclusion" and "no collision check" both caught)
Task 2: Ruling: e2e notification checks matched the preview pane / file list ("node_modules", "Tugas.zip") — tightened to notification-only text ("Tugas.zip · ", "skipped node_modules") and lacks_match now requires the zip to exist — cost if wrong: none, checks are stricter.
Task 2: Ruling: dropped the plan's "Zipping …" start notice — yazi shows only the 3 oldest notifications, so 2 per zip hid the result and its "skipped" line on back-to-back zips (found by e2e, reproduced 3/3); long zips still show as "1 left" in the status bar (verified with a 300 MB folder, 10 s) — cost if wrong: no explicit start toast on a long zip.
Task 2: complete (tests: bash ~/.config/yazi/tests/share-zip.e2e.sh → ALL PASS, 3/3 runs; share-zip.test.sh still ALL PASS)
Task 3: Ruling: e2e c A cases acted on the x.txt/y.txt selection left by the multi case (correct yazi behaviour) — test now presses Esc first — cost if wrong: none.
Task 3: complete (compress.yazi pinned 80e5268, identical to reviewed upstream; tests: share-zip.e2e.sh → ALL PASS 3/3 runs, 14 checks; share-zip.test.sh → ALL PASS)
Final review: fresh reviewer (anthropic/claude-opus-5-5), verdict "ship after fixes".
Final: Ruling: re-graded #2 unreadable folder, #3 symlink loop, #5 visible/leftover zip temp file from Minor to Important — #2 silently ships an incomplete zip like #1, #3 is unbounded disk use, #5 breaks the spec's "never a half-written zip" — cost if wrong: a little extra code.
Final: Ruling: #1 same-named items fail with a clear message rather than zipping from a common parent — keeps the spec's "each item keeps its own top-level entry" predictable — cost if wrong: user zips them in two steps.
Final: fixed #1 same-basename merge — same_basename_* RED→GREEN, suite 61/61
Final: fixed #2 unreadable folder unreported — unreadable_folder_flag RED→GREEN, suite 61/61
Final: fixed #3 symlink loop runs forever — symlink_loop_* RED→GREEN, suite 61/61
Final: fixed #5 zip temp visible/left on TERM/HUP — interrupted_{TERM,HUP}_* RED→GREEN, suite 61/61; e2e ALL PASS 2/2
Final: Ruling: #7 leaked /tmp/share-zip.$$.err disappeared as a side effect of #5 (error output now lives in the hidden work folder) — verified 0 leftovers — cost if wrong: none.
Final: minor (deferred): #4 c a inside search results shows a confusing realpath error
Final: minor (deferred): #6 two c a presses on the same item at once — second fails with "couldn't create"
Final: minor (deferred): #8 snap-PATH unit test can't fail (no zip in the snap); e2e covers 7z only
Final: minor (deferred): #9 e2e pgrep fallback could read the user's own yazi (read-only)
Final: minor (deferred): #10 selection stays after c a (same as compress.yazi)
