packages := "bat btop claude ghostty git herdr-app nvim opencode pi rex starship stow tmux zsh"

default:
    @just --list

# herdr-app, claude, opencode, rex get --no-folding: their apps write runtime state next to tracked files, keep it out of the repo
install *pkgs=packages:
    for p in {{pkgs}}; do stow -v $(case $p in (herdr-app|claude|opencode|rex) echo --no-folding;; esac) -t "$HOME" "$p" || exit; done

uninstall *pkgs=packages:
    for p in {{pkgs}}; do stow -v $(case $p in (herdr-app|claude|opencode|rex) echo --no-folding;; esac) -D -t "$HOME" "$p" || exit; done

restow *pkgs=packages:
    for p in {{pkgs}}; do stow -v $(case $p in (herdr-app|claude|opencode|rex) echo --no-folding;; esac) -R -t "$HOME" "$p" || exit; done
