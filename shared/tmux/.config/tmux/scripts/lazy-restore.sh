#!/usr/bin/env bash
# Lazy process restore for tmux-resurrect: after a restore, a pane's program
# (nvim, opencode, ...) only starts when its session is first opened.
# Design: ~/.config/tmux/docs/2026-11-19-lazy-restore-design.md
#
#   stash          pre-restore-pane-processes hook: remember each pane's restore
#                  command in pane options, then turn resurrect's process
#                  restore off for this run. Must be *sourced* by the hook
#                  (". lazy-restore.sh stash"): it needs restore.sh's own
#                  pane_exists / EXISTING_PANES_VAR.
#   unstash        post-restore-all hook: turn process restore back on
#   run SESSION_ID client-attached / client-session-changed hook
#   fixsave FILE   post-save-layout hook: write still-pending programs back
#                  into the save file so an early auto-save does not drop them

RESURRECT="$HOME/.tmux/plugins/tmux-resurrect/scripts"

lazy_stash() {
	if ! declare -F pane_exists >/dev/null; then
		tmux display-message "lazy-restore: stash must be sourced from restore.sh"
		return 1
	fi
	restore_pane_processes_enabled || return 0

	local name full session window pane cmd pane_cmd target
	awk 'BEGIN { FS="\t"; OFS="\t" } /^pane/ && $11 !~ "^:$" { print $2, $3, $6, $10, $11 }' "$(last_resurrect_file)" |
		while IFS=$'\t' read -r session window pane name full; do
			pane_cmd="${full#:}"
			_process_should_be_restored "$pane_cmd" "$session" "$window" "$pane" || continue
			cmd="$(_get_inline_strategy "$pane_cmd")"
			if [ -z "$cmd" ]; then
				if _strategy_exists "$pane_cmd"; then
					cmd="$("$(_get_strategy_file "$pane_cmd")" "$pane_cmd" "")"
				else
					cmd="$pane_cmd"
				fi
			fi
			target="=${session}:${window}.${pane}"
			tmux set -p -t "$target" @lazy_cmd "$cmd" \; set -p -t "$target" @lazy_name "$name" \; set -p -t "$target" @lazy_full "$full"
		done

	tmux set -g @lazy-saved-processes "$(tmux show -gqv @resurrect-processes)"
	tmux set -g @resurrect-processes 'false'
}

lazy_unstash() {
	if [ -n "$(tmux show -gqv @lazy-saved-processes)" ]; then
		tmux set -g @resurrect-processes "$(tmux show -gqv @lazy-saved-processes)"
		tmux set -gu @lazy-saved-processes
	fi
}

lazy_run() {
	# attaching fires client-session-changed and client-attached together: take
	# a lock so only one of them sends each pane's command
	exec 9>"${TMPDIR:-/tmp}/tmux-lazy-restore-$(id -u).lock"
	flock 9
	local pane cmd
	tmux list-panes -s -t "$1" -F '#{pane_id}	#{@lazy_cmd}' |
		while IFS=$'\t' read -r pane cmd; do
			[ -n "$cmd" ] || continue
			tmux set -pu -t "$pane" @lazy_cmd \; set -pu -t "$pane" @lazy_name \; set -pu -t "$pane" @lazy_full \; send-keys -t "$pane" "$cmd" Enter
		done
}

lazy_fixsave() {
	local file="$1" pending
	pending="$(tmux list-panes -a -F '#{session_name}	#{window_index}	#{pane_index}	#{@lazy_name}	#{@lazy_full}' | awk -F'\t' '$5 != ""')"
	[ -n "$pending" ] || return 0
	PENDING="$pending" awk 'BEGIN {
			FS = "\t"; OFS = "\t"
			n = split(ENVIRON["PENDING"], rows, "\n")
			for (i = 1; i <= n; i++) { split(rows[i], f, "\t"); key = f[1] SUBSEP f[2] SUBSEP f[3]; nm[key] = f[4]; fl[key] = f[5] }
		}
		$1 == "pane" && (($2 SUBSEP $3 SUBSEP $6) in fl) { k = $2 SUBSEP $3 SUBSEP $6; $10 = nm[k]; $11 = fl[k] }
		{ print }' "$file" >"$file.lazy" && mv "$file.lazy" "$file"
}

case "$1" in
stash | unstash) "lazy_$1" ;;
run | fixsave) "lazy_$1" "$2" ;;
esac
