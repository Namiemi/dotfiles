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
- `~/.config/zsh` is set as `ZDOTDIR` by `/etc/zsh/zshenv` on Mint.

Run the installer tests with `./tests/install.test.sh`.

## NixOS (home-manager)

Only `shared/` is meant for NixOS. zsh is configured separately there with `programs.zsh`.

**flake.nix**: add the repo as a non-flake input and pass it to home-manager:

```nix
inputs.dotfiles = {
  url = "git+ssh://git@github.com/Namiemi/dotfiles";  # private repo; needs your SSH key
  flake = false;
};

# where home-manager is set up:
home-manager.extraSpecialArgs = { inherit (inputs) dotfiles; };
```

**home.nix**:

```nix
{ config, pkgs, dotfiles, ... }:
let s = "${dotfiles}/shared";
in {
  home.packages = with pkgs; [ kitty ghostty neovim tmux lazygit btop fastfetch ];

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
- **tmux plugins:** clone tpm as on Mint.
