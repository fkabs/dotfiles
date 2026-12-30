# Dotfiles

Personal dotfiles for macOS and Linux, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level directory is a stow package that mirrors `$HOME`.
See [AGENTS.md](AGENTS.md) for conventions and gotchas (written for coding agents, the
reference for humans too).

## Packages

| Package | Linked to | What |
|---|---|---|
| `bat` | `~/.config/bat` | theme `ansi` (takes the terminal's colors), style |
| `btop` | `~/.config/btop` | config, theme |
| `claude` | `~/.claude` | Claude Code: settings, global instructions, rules, skills, theme, statusline |
| `ghostty` | `~/.config/ghostty` | terminal config, theme |
| `git` | `~/.gitconfig`, `~/.gitignore_global`, `~/.gitattributes` | aliases, difftools, SSH signing key |
| `nvim` | `~/.config/nvim` | Neovim with lazy.nvim, one file per plugin |
| `opencode` | `~/.config/opencode` | opencode: providers, MCP, instructions, skills, theme |
| `pi` | `~/.pi` | pi: settings, models, MCP, instructions, rules, skills, theme |
| `rex` | `~/.config/rex` | [Rex](https://www.superlogical.com/rex) keybindings, prefix `C-Space` as in tmux, theme file |
| `starship` | `~/.config/starship` | prompt |
| `stow` | `~/.stow-global-ignore` | stow's ignore list: its defaults plus `.DS_Store` |
| `tmux` | `~/.config/tmux` | prefix `C-Space`, TPM plugins; for servers, only installed by name (`just install tmux`) |
| `zsh` | `~/.zshenv`, `~/.config/zsh` | shell config, functions, completions, plugin list |

`via/` is not a package: keyboard layouts for the VIA app, imported by hand.

`scripts/` is not one either. To sync the pi and opencode models with the USTP servers (VPN),
run `/ustp-bifrost-setup` in Claude Code or opencode, `/skill:ustp-bifrost-setup` in pi.

## Install

This repo is config-only: it symlinks config into `$HOME`, it does not install the
CLI tools those configs assume. **Install the [tools](#tools) yourself first** (Homebrew
on both macOS and Linux, or however you prefer); almost nothing here checks whether a
tool is installed before using it; a missing one just errors loudly at shell startup.

1. Clone to `~/.dotfiles` (`.zshenv` sets `DOTFILES` to that path).
2. `mkdir -p ~/.config ~/.pi/agent`. Stow links a whole directory when the target does
   not exist yet; without this, `~/.pi` (and on a small install `~/.config`) becomes a
   link into the repo and apps write their state, logins included, into it.
3. `cp zsh/.config/zsh/.zsh_secrets.example zsh/.config/zsh/.zsh_secrets` and fill it in
   (gitignored; the shell warns while it is missing).
4. `just install`, or only some packages: `just install zsh git nvim tmux`.
5. `pre-commit install`: every commit is scanned for secrets by
   [betterleaks](https://github.com/betterleaks/betterleaks), which must be on `PATH`.

Then, per package:

- **tmux** (servers): `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, start
  tmux, prefix + `I` installs the plugins.
- **nvim**: the first start installs plugins and Mason tools. `uv tool install ruff`
  and `uv tool install debugpy` (not from Mason; the debugger looks for `~/.local/share/uv/tools/debugpy`).
- **git**: `.gitconfig` holds my name, email and signing key path, change them if you
  reuse it. The signing key `~/.ssh/keys/id_ed25519.pub` and `~/.ssh/allowed_signers` are
  not in the repo.
- **rex**: in the app, Settings > Themes > Import Theme, pick
  `~/.config/rex/themes/rose-pine-moon` (once per machine). After `just install`, run
  `rex skill setup --session-naming=false`: it writes the `rex` skill for Claude Code, pi and
  opencode (the Claude Code hook is already in the `claude` package).
- **opencode**: `opencode service restart` from a shell that has `.zsh_secrets` loaded.

## Update

- `brewup` updates Homebrew, zsh and Neovim plugins and the agent CLIs. Commit
  `nvim/.config/nvim/lazy-lock.json` afterwards.
- `just restow [pkgs]` after pulling added or removed files, `just uninstall [pkgs]` removes
  the links.

## Tools

### Required

Assumed installed and on `PATH`. Nothing is guarded against these being missing:

- [`zsh`](https://www.zsh.org/)
- [`git`](https://git-scm.com/)
- [GNU `stow`](https://www.gnu.org/software/stow/)
- [`just`](https://github.com/casey/just)
- **Homebrew**: macOS (`/opt/homebrew` or `/usr/local`) or [Linuxbrew](https://docs.brew.sh/Homebrew-on-Linux) (`/home/linuxbrew/.linuxbrew`). Auto-detected from all three prefixes
- [`bat`](https://github.com/sharkdp/bat): replaces `cat`, used as `$MANPAGER`
- [`eza`](https://github.com/eza-community/eza): directory previews in `fzf-tab`
- [`fzf`](https://github.com/junegunn/fzf): fuzzy completion and keybindings
- [`zoxide`](https://github.com/ajeetdsouza/zoxide): smart `cd`
- [`starship`](https://starship.rs/): prompt
- [`direnv`](https://direnv.net/): per-directory env loading
- [`uv`](https://docs.astral.sh/uv/): Python tool manager, shell completions loaded at startup
- [`neovim`](https://neovim.io/): `vi`/`vim` alias to `nvim`. **0.12.0+** (required by
  nvim-treesitter's `main` branch)
- [`tree-sitter`](https://github.com/tree-sitter/tree-sitter) CLI, **0.26.1+**
  (`brew install tree-sitter-cli`, the `tree-sitter` formula is lib-only): parser
  compilation for nvim-treesitter; not npm
- a C compiler (`cc`/`gcc`/`clang`) and `make`: parser compilation for nvim-treesitter,
  build of telescope-fzf-native; present by default on macOS (Xcode CLT), may be missing
  on a headless Linux box
- [`ripgrep`](https://github.com/BurntSushi/ripgrep): Telescope's text search in nvim
- Node.js (`npm`, `npx`): Mason installs most language servers with npm; Claude Code's
  statusline runs through `npx`
- [`gh`](https://cli.github.com/): git credential helper
- [`antidote`](https://github.com/mattmc3/antidote): zsh plugin manager; self-clones
  to `~/.antidote` on first shell start, no manual install needed
- [`pre-commit`](https://pre-commit.com/) and
  [`betterleaks`](https://github.com/betterleaks/betterleaks): the secret scan on commit
- a [Nerd Font](https://www.nerdfonts.com/), here FiraCode Nerd Font Mono: the
  prompt and tmux use its glyphs

### Apps and agents

Only needed for their own package, but `brewup` updates the three agent CLIs without checking:

- [Ghostty](https://ghostty.org/)
- [Rex](https://www.superlogical.com/rex): terminal multiplexer (`rex`)
- Claude Code (`claude`), pi (`pi`), opencode (`opencode`)

### Optional

Only used on demand, or genuinely macOS-only regardless of what's installed:

- Difftools for `git difftool -t <name>`: Beyond Compare (`bc`, the default, also the
  mergetool), VS Code (`vscode`, needs `code` on `PATH`, also for `Alt+e` in Rex),
  [`difftastic`](https://github.com/Wilfred/difftastic) (`difft`), `exiftool`
- [`agent-browser`](https://github.com/vercel-labs/agent-browser): browser automation for
  the coding agents (the `agent-browser` skill in all three)
- [`btop`](https://github.com/aristocratos/btop): **1.4.7+** config format (GPU keys)
- [Ghostscript](https://www.ghostscript.com/) (`gs`): used by the `cpdf` zsh function
- `docker`: completions, the `dockervol` function and two aliases
- [`jq`](https://jqlang.org/) and `curl`: `scripts/ustp-bifrost-sync`
- [`lazygit`](https://github.com/jesseduffield/lazygit): the Lazygit popup in Rex and tmux
  (prefix `Alt+g`; prefix `Alt+v` opens Neovim, prefix `t` a shell; prefix `Alt+e` opens
  VS Code, in Rex only)
- [`tmux`](https://github.com/tmux/tmux): on servers
- `dig`: the `myip` alias (public IP address)
- `wl-clipboard` or `xclip` (Linux): `pbcopy`/`pbpaste`
- `mole`: shell completion only
- `mas`: Mac App Store CLI, only used by `brewup` (macOS only, no Linux equivalent)
- `vim`: `$EDITOR`, `$VISUAL` and `$SUDO_EDITOR`; needs a real `vim` on `PATH` since the
  `vim`/`nvim` alias only applies in an interactive shell (not under sudo, not when git
  opens an editor)
