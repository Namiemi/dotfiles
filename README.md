# dotfiles

My Linux Mint configs. The `shared/` half is also used by my NixOS (Hyprland) install through home-manager.

```
shared/   works on both systems
  kitty  ghostty  nvim  tmux  starship  lazygit  btop  fastfetch  git
mint/     Mint / i3 / X11 only
  zsh  i3  i3mod  polybar  picom  rofi  wal  yazi  bash
```

Each folder is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`,
e.g. `shared/kitty/.config/kitty/` ends up as `~/.config/kitty`.

## Linux Mint

```sh
sudo apt install stow
git clone git@github.com:Namiemi/dotfiles.git ~/Projects/dotfileMint
cd ~/Projects/dotfileMint
./install.sh          # or: ./install.sh shared | ./install.sh mint
```

`install.sh` does a dry run first. If any file already exists where a link should go, it lists the conflicts and links nothing. Move those files away and run it again.

Because the links point into this repo, editing `~/.config/...` edits the repo. Commit and push as usual.

Extras that are not in the repo:
- **tmux plugins:** `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, then `prefix + I` inside tmux.
- **zsh plugins** install themselves on the first shell start (`plugins.zsh`).
- **zsh needs `ZDOTDIR`.** Stock Mint doesn't set it. Add this to `/etc/zsh/zshenv`:
  ```sh
  if [[ -d "$XDG_CONFIG_HOME/zsh" ]]; then export ZDOTDIR="$XDG_CONFIG_HOME/zsh"; fi
  ```
  (`XDG_CONFIG_HOME` must be set first, e.g. `export XDG_CONFIG_HOME="$HOME/.config"` just above it.)
- **The theme script changes shared files.** `~/.local/bin/wal-polybar` (not in this repo) writes new colours into `shared/kitty/.../current-theme.conf`, `shared/starship/.../starship.toml` and `shared/btop/.../themes/pywal.theme`. Changing the wallpaper therefore shows up as a git change, and NixOS gets the palette you last committed. Commit it if you like the theme, or `git checkout` those files to throw it away.

Run the installer tests with `./tests/install.test.sh`.

## NixOS (home-manager)

Only `shared/` is meant for NixOS. zsh is configured separately there with `programs.zsh`.

**flake.nix**: add the repo as a non-flake input and pass it to home-manager:

```nix
inputs.dotfiles = {
  url = "git+ssh://git@github.com/Namiemi/dotfiles";  # private repo; needs your SSH key
  flake = false;
};

# home-manager as a NixOS module:
home-manager.extraSpecialArgs = { inherit (inputs) dotfiles; };
# or standalone home-manager:
# homeManagerConfiguration { ...; extraSpecialArgs = { inherit (inputs) dotfiles; }; }
```

Because the repo is private, fetch it **as your user** (which has the GitHub SSH key) before rebuilding. `sudo nixos-rebuild` runs as root, which has no key:

```sh
nix flake update dotfiles      # as your user, in the flake folder
sudo nixos-rebuild switch --flake .
```

**home.nix**:

```nix
{ config, pkgs, dotfiles, ... }:
let s = "${dotfiles}/shared";
in {
  home.packages = with pkgs; [ kitty ghostty neovim tmux lazygit btop fastfetch gh wl-clipboard ];

  xdg.configFile."kitty".source         = "${s}/kitty/.config/kitty";
  xdg.configFile."ghostty".source       = "${s}/ghostty/.config/ghostty";
  xdg.configFile."tmux".source          = "${s}/tmux/.config/tmux";
  xdg.configFile."lazygit".source       = "${s}/lazygit/.config/lazygit";
  xdg.configFile."btop".source          = "${s}/btop/.config/btop";
  xdg.configFile."fastfetch".source     = "${s}/fastfetch/.config/fastfetch";
  xdg.configFile."git".source           = "${s}/git/.config/git";
  xdg.configFile."starship.toml".source = "${s}/starship/.config/starship.toml";

  # nvim writes lazy-lock.json, so it needs a writable link to a local clone
  # (git clone git@github.com:Namiemi/dotfiles.git ~/dotfiles):
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/shared/nvim/.config/nvim";

  programs.starship.enable = true;  # hooks into zsh; leave `settings` empty so it uses the file above
}
```

Watch out for:
- **Don't also generate these files from Nix.** `programs.kitty.enable`, `programs.git.enable` and `programs.tmux.enable` each write their own config file, which clashes with the lines above. Install those apps with `home.packages` instead. `programs.starship.enable` is fine as long as `settings` is left empty.
- **Updating:** files linked from the flake input are read-only copies. After pushing changes from Mint, run `nix flake update dotfiles` and rebuild. For live editing on NixOS, use `mkOutOfStoreSymlink` to a local clone for everything, as with nvim.
- **ghostty** reads optional pywal colours from `/home/abhisava/.cache/wal/ghostty-colors`. If that file doesn't exist, ghostty skips it.
- **tmux plugins:** clone tpm as on Mint. tmux copies with `wl-copy` under Wayland and `xsel` under X11.
- **git config and btop config are read-only** when linked from the flake. `git config --global ...` and btop's settings menu can't save. Switch those to `mkOutOfStoreSymlink` (like nvim) if you need to change them from NixOS.
