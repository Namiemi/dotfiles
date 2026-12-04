# Dotfiles repo (Mint + NixOS) — design

## Intent
Put the Linux Mint configs on GitHub so the ones that also make sense on the
NixOS/Hyprland install (separate partition, separate home) can be pulled in
there by home-manager. The repo is the single copy of each shared config.

## Goals
- One repo at `~/Projects/dotfileMint`, pushed to GitHub as `Namiemi/dotfiles` (private).
- Shared configs usable as-is on both systems.
- Mint: configs live in the repo and are symlinked into `~` / `~/.config`,
  so editing in place edits the repo.
- NixOS: the flake takes the repo as an input (`flake = false`) and
  `home.nix` points at files with `xdg.configFile."<name>".source = ...`.

## Non-goals
- Not migrating NixOS config into this repo (that was approach B).
- No Nix/home-manager on Mint (approach C).
- Not rewriting configs as Nix options.

## Anti-goals
- Any secret, token or login in the repo (even private).
- Backup clutter (`*.bak*`, `polybar_backup_*`, `*.save1`, etc.).
- Breaking the running Mint setup during migration.

## Approaches considered
- **A. Plain files + Stow on Mint + flake input on NixOS** — chosen. Keeps
  files normal, NixOS config stays separate.
- B. Same plus NixOS flake in this repo — rejected: user wants NixOS config separate.
- C. home-manager on Mint too — rejected: heavy, rewrites i3/polybar in Nix.

## Decisions
- **Shared (Mint + NixOS):** kitty, ghostty, nvim, tmux, starship,
  lazygit, btop, fastfetch, git config.
- **Mint-only:** zsh (`~/.config/zsh`), i3, i3mod, polybar, picom, rofi, wal,
  yazi (its config hard-codes snap, Thunar and `~/.local/bin/desnap`), `.bashrc`.
- **zsh:** stays separate per system. Mint zsh files go in the repo, but
  cloned plugins (`~/.config/zsh/plugins/*`) are excluded and re-fetched by an
  install step. NixOS keeps its own `programs.zsh`.
- **Excluded always:** gh, rclone, ssh, gnupg, browsers, AI-tool dirs,
  `.mylogin.cnf`, histories, caches, backups.
- **Mint tool:** GNU Stow, one package per app, grouped into `shared/` and `mint/`.
- Secret scan before first push.
- Repo starts private.

## Left to the builder
- Exact Stow package layout and the `.gitignore` contents.
- How to move live files into the repo safely (back up first, then `stow`).
- Plugin re-fetch mechanism for zsh (script or listed in README).
- Which tmux file is canonical (`~/.tmux.conf` vs `~/.config/tmux`).
- A README with Mint install steps and a ready-to-paste `flake.nix`/`home.nix`
  snippet for NixOS.
