# AGENTS.md

Agent guidance for this repo (Claude Code, pi, opencode). pi and opencode read `AGENTS.md`
directly; Claude Code reads `CLAUDE.md`, a one-line `@AGENTS.md` import. Edit this file only.

## Overview

Dotfiles for macOS and Linux (work laptop, Linux laptop, headless servers), managed
with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level dir is a stow
package mirroring `$HOME` (`zsh/.config/zsh/.zshrc` → `~/.config/zsh/.zshrc`).
Config-only: tools are installed separately, see [README.md](README.md).

**The repo is public.** No secrets, internal hostnames or URLs, or machine names in tracked
files or commit messages. Such values go in `.zsh_secrets`.

Packages: `bat`, `btop`, `claude`, `ghostty`, `git`, `nvim`,
`opencode`, `pi`, `rex`, `starship`, `stow`, `tmux`, `zsh`. Not packages: `via/` (see [VIA](#via))
and `scripts/` (repo tooling, run from the checkout).

## Commands

```zsh
just install              # stow all packages except tmux
just install nvim tmux    # stow only these
just uninstall [pkgs]     # remove symlinks
just restow [pkgs]        # re-link (after adding/removing files in a package)
stow -n -v -R -t "$HOME" <pkg>   # dry run, check before touching $HOME
```

Checks after an edit: `zsh -n <file>` for zsh, `jq empty <file>` for JSON, the dry run
above for anything that adds, moves or removes a file.

Commits run a [betterleaks](https://github.com/betterleaks/betterleaks) secret scan via
pre-commit (`.pre-commit-config.yaml`). Never bypass it. The hook is per clone
(`pre-commit install`) and calls the `betterleaks` binary on `PATH`.

Commit scope is usually the package name (`feat(nvim):`), comma-separated for several
(`feat(claude,pi,opencode):`).

## Stow Folding

- **Default: folded.** Stow links a whole dir when it can (`~/.config/nvim` → repo).
  New repo files show up instantly, but anything the app writes there lands in the
  repo. Intended for `btop` (it rewrites `btop.conf`, expect a dirty `git status`).
- **`claude`, `opencode` and `rex`: `--no-folding`** (the `case` in
  `justfile`). Their apps (and, for opencode, the superpowers installer) write runtime
  state next to tracked config, so only tracked files are linked into real dirs (for
  `rex` a precaution, not verified that it writes there). Cost: a new tracked file needs
  `just restow <pkg>`, and a file the app creates in `$HOME` (e.g. a skill made inside
  Claude Code) must be moved into the repo and restowed.
- **A missing target dir is folded whole.** On a machine without `~/.pi`, `just install`
  links `~/.pi` itself into the repo, and pi then writes `auth.json`, sessions and caches
  into `pi/.pi/agent/` (gitignored by an allowlist: a new top-level name there needs its own
  `!` line in `.gitignore`, or git never shows it). Same for `~/.config` when every installed
  package reaches it through one package (`just install zsh git` on a fresh server). So:
  `mkdir -p ~/.config ~/.pi/agent` before the first install (README, step 2). `~/.pi/rules`
  and, below `~/.pi/agent`, `skills`, `agents`, `themes` and `extensions` are still dir
  links (`extensions` only if pi had not created it before the install): what pi writes there
  lands in the repo.
- Stow ignores `.gitignore`: any untracked file physically inside a package dir gets
  linked too. Keep app state out of package dirs.
- The ignore list is tracked: `stow/.stow-global-ignore` → `~/.stow-global-ignore`, stow's
  built-in list plus `.DS_Store` (a global file replaces the built-in list, so keep the
  defaults in it).
- Docs inside a package: only `<pkg>/README.md` at the package root is safe (the
  ignore list has `^/README.*`). An `AGENTS.md` there, or a README deeper down, is linked
  into `$HOME`.
- **Symlink replaced by a regular file.** Some writers swap the link for a real file
  (Claude Code → `~/.claude/settings.json`).
  Fix: `cp` the file back into the repo, `rm` the target (stow won't link over a
  regular file), `just install <pkg>`.

## Cross-Platform: OS Gates, Not Tool Checks

Tools the README lists as required are assumed installed; never guard those on "is X on
PATH". Guard only what has no Linux equivalent at all, and optional tools (`.zsh_config`:
`docker`, `mole`, `~/.elan/bin`, `~/.opencode/bin`):

- `zsh/.zshenv`: `[[ $(uname) == Darwin/Linux ]]` for `$BROWSER`, TeX Live. `.zshenv`
  stays exports-only.
- `zsh/.config/zsh/.zsh_config`: the ssh-agent block checks state (existing socket, systemd
  socket, else own agent), so no OS gate. It can't live in `.zshenv` (it starts a process).
- `zsh/.config/zsh/.zprofile`: loads Homebrew by probing all three prefixes (macOS
  arm64/Intel, Linuxbrew). It's an `eval`, so login shells only.
- `functions/{brewup,brewzap,backup}`: `(( $+commands[mas] ))`,
  `(( $+commands[defaults] ))` guard macOS-only APIs; `antidote`/`brew`/`nvim`/`claude`/
  `opencode`/`pi` calls are unconditional.
- `.zsh_aliases`: `localip` keys off `ipconfig`; `pbcopy`/`pbpaste` shim to
  `wl-copy`/`xclip` on Linux.
- `git/.gitconfig`: credential helper is PATH-resolved `gh`; Beyond Compare (`bc`)
  stays default difftool/mergetool (soft failure on Linux, `-t difft` works anywhere).

## Zsh (`zsh/`)

- `ZDOTDIR=~/.config/zsh`; only `~/.zshenv` lives in `$HOME`.
- `.zshrc` sources `.zsh_{aliases,binds,config,opts,styles}`, then `.zsh_secrets`.
- Secrets: `.zsh_secrets` holds real values (gitignored, never commit, never print);
  `.zsh_secrets.example` is the tracked template. Add new vars to both. `.zshrc` warns
  on stderr if `.zsh_secrets` is missing.
- History, compdump and uv completion cache live in `$XDG_STATE_HOME/zsh`, not
  `$ZDOTDIR`.
- `functions/` autoloaded; matching completions in `completions/_<name>`.
- Plugins: antidote, list in `plugins/.zsh_plugins.txt` (self-clones to `~/.antidote`).
- `PIP_REQUIRE_VIRTUALENV=true` (bypass: `gpip`/`nopip`). `sudo`/`please` expand to
  `sudo -E HOME=$HOME ` so root tools read user config. `EDITOR`, `VISUAL` and
  `SUDO_EDITOR` are `vim` (real binary; the `vim`→`nvim` alias doesn't apply under sudo
  or when git opens an editor).
- Names that don't mean the usual thing in an interactive shell: `cat` is `bat`,
  `fzf` adds a preview, `cd` is a function
  that also activates/deactivates `./.venv`, `pi` is a wrapper that filters one stderr
  warning. In a function or alias that needs the real one, write `command <name>`
  (`builtin cd`).

## Neovim (`nvim/`)

`init.lua` loads `fkabs.core` (options, keymaps; leader `<Space>`, localleader `\`) and
`fkabs.lazy` (lazy.nvim bootstrap). One file per plugin in `lua/fkabs/plugins/`, LSP
in `plugins/lsp/`; both dirs are auto-imported, so a new plugin is just a new file.
`lazy-lock.json` is tracked (pinned plugin versions across machines): commit it after
`:Lazy update` or `brewup` (which runs `Lazy! sync`). Python tools are not Mason's: `ruff`
and `debugpy` come from `uv tool install`, and `dap-python.lua` hardcodes
`~/.local/share/uv/tools/debugpy/bin/python`. lazy's update checker and Mason's install on
start are off as root (`sudo` keeps `$HOME`, so root's files would land in
`~/.local/share/nvim` and block later fetches); a plugin stuck behind upstream, or a Mason
npm tool failing with `EACCES`, is repaired with
`sudo chown -R "$USER" ~/.local/share/nvim ~/.cache/nvim ~/.npm`.

## Other Packages

- **git**: SSH signing is set up (key `~/.ssh/keys/id_ed25519.pub`,
  `~/.ssh/allowed_signers`, neither in the repo) but not switched on: there is no
  `commit.gpgsign`, sign with `-S`. Rerere, aliases, four difftools (`bc` default,
  `vscode`, `difft`, `exiftool`).
- **tmux**: prefix `C-Space`, TPM at `~/.tmux/plugins/tpm/tpm`, plugins cached in
  `$XDG_CACHE_HOME/tmux/plugins`. Only for servers, so not in the `justfile` default. Its
  bindings mirror `rex`'s `keymaps.lua`; keep the two in step, except `Alt+e` (VS Code)
  and `Alt+o` (Finder), which are Rex only: servers have neither.
- **rex**: `init.lua` loads `actions.lua` (custom actions) and `keymaps.lua` (keybindings).
  After an edit: `rex config check`, then `rex config reload`. `themes/rose-pine-moon` (from
  [rose-pine/rex](https://github.com/rose-pine/rex)) is only the import source: the app keeps
  its own copy, so re-import after changing it.
- **btop**: config format 1.4.7+ (GPU keys).
- **Theme**: rose-pine-moon everywhere (ghostty, rex, tmux, starship, btop, nvim,
  pi, claude theme and statusline, opencode). bat uses `--theme=ansi` to inherit the terminal palette.

## Claude Code, pi & opencode (`claude/`, `pi/`, `opencode/`)

| | Claude Code (`claude/.claude/`) | pi (`pi/.pi/`) | opencode (`opencode/.config/opencode/`) |
|---|---|---|---|
| Settings | `settings.json` | `agent/settings.json`, `agent/mcp.json`, `agent/models.json`, `agent/keybindings.json` | `opencode.json` (plugins, provider, mcp), `cli.json` (theme) |
| Global instructions | `CLAUDE.md` | `agent/AGENTS.md` | `AGENTS.md` (+ rules inlined) |
| Rules | `rules/` | `rules/` | inlined in `AGENTS.md` |
| Skills | `skills/` | `agent/skills/` | reads `~/.claude/skills`; tracked: `agent-browser`, `anatomy`, `diagram-design`, `security-audit`, `ustp-bifrost-setup` |
| Hooks / extensions | Rex `SessionStart` hook and plugins (`enabledPlugins`), both in `settings.json` | `agent/extensions/` (only the footer's `theme.json`), `packages` in `settings.json` | plugins via `plugins` in `opencode.json` |
| Agents | — | `agent/agents/` | `agents/` |
| Themes | `themes/` | `agent/themes/` | `themes/` |
| Statusline | `claude-powerline.json` ([claude-powerline](https://github.com/Owloops/claude-powerline), TUI style) | — | — |

Kept in sync by hand, except the generated USTP model settings:

- `claude/.claude/CLAUDE.md` ↔ `pi/.pi/agent/AGENTS.md` ↔ `opencode/.config/opencode/AGENTS.md`:
  same body, only the H1 differs.
- `claude/.claude/rules/*.md` ↔ `pi/.pi/rules/*.md`: same body, pi copies add
  `pi-rules` frontmatter (`description`, `tools`, `dedupe`).
- Rules in opencode are **appended to its `AGENTS.md`** (each under a
  `<!-- rule: <name> -->` comment, verbatim). The `instructions` key in `opencode.json`
  did not load them (tested v2.0.24, glob and explicit paths, `~` and `{env:HOME}`).
- `security-audit` ([cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill),
  its `skills/security-audit/`): identical copies in all three, refresh by replacing them.
- `rex` skill: not tracked, Rex owns it. `rex skill setup --session-naming=false` (once per
  machine) writes it to `~/.claude/skills/rex` and, for pi and opencode, `~/.agents/skills/rex`;
  a later run without the flag keeps the choice. It also writes the `SessionStart` hook into
  the tracked `settings.json`. Session naming is off because sessions are named after projects.
- `agent-browser` ([vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser)):
  identical copies in all three of the stub the CLI ships
  (`$(agent-browser skills path agent-browser)/SKILL.md`), which loads the real guide from the CLI.
- `anatomy` ([wheresryan22/anatomy](https://github.com/wheresryan22/anatomy), repo root
  is the skill): identical copies in all three, trimmed from 25+ to 2 MB. Refresh by re-cloning
  without `.github`, `tests`, `evals`, community docs, README and the built
  `examples/*.html`/`*.pdf`.
- `diagram-design`: a plugin in Claude Code, a `packages` entry in pi, a tracked copy of the
  plugin's `skills/diagram-design/` in opencode (refresh by replacing it, then
  `just restow opencode`).
- `ustp-bifrost-setup`: this repo's own skill, identical copies in all three; it runs
  `scripts/ustp-bifrost-sync`. opencode's TUI doesn't offer skills as slash commands
  (tested v2.7.0), so `opencode/.../commands/ustp-bifrost-setup.md` points to it.
- `pi/.pi/agent/agents/*.md` ↔ `opencode/.../agents/*.md`: same body, opencode adds
  `mode: subagent`.
- `pi/.pi/agent/mcp.json` ↔ `mcp` in `opencode.json`: context7 and github in both
  (different schema). Secrets come from `.zsh_secrets`, as `${VAR}` in pi and
  `{env:VAR}` in opencode; no OAuth needed.
- Claude Code MCP servers (none at user scope now; context7 and github come from plugins)
  would live in untracked `~/.claude.json`, not tracked here.
- USTP model settings (`modelOverrides` for the `bifrost` provider in pi's `models.json`,
  `enabledModels` in pi's `settings.json`, the models of the opencode `ustp-bifrost` provider)
  are generated, don't edit them by hand: run the `ustp-bifrost-setup` skill
  (`scripts/ustp-bifrost-sync`, needs the VPN; the why is in its header). The provider is
  called `bifrost` in pi because `pi-bifrost-provider` hardcodes that id. New models reach
  opencode only through the script, it does not discover them.

Only skills are portable between the three; commands, plugins and hooks use different
formats/runtimes.

### pi specifics

- Packages (`packages` in `settings.json`, installed at startup): `pi-subagents`,
  superpowers, `pi-rules`, `pi-bifrost-provider`, diagram-design,
  `pi-powerline-footer`.
- Keep `pi` out of the `--no-folding` case: `pi-rules` skips a rule file whose real path
  is outside the rules dir ("symlink escape"). `~/.pi/rules` is one dir link, so pi's
  rules load; as per-file links they would not. It also scans `~/.claude/rules`, where the
  files are per-file links: those are the skips the `pi` wrapper in `.zsh_aliases` hides.
- `pi-powerline-footer` draws pi's footer: config in the `powerline` block of
  `agent/settings.json`, segment colors in `agent/extensions/powerline-footer/theme.json`.

### opencode specifics

- superpowers installs from `plugins` in `opencode.json`.
- Never track `service.json` (password) or `opencode.json.bak` (both gitignored).
- opencode runs a background service that caches config and its own env: after edits run
  `opencode service restart` (from a shell with `.zsh_secrets` loaded).

## VIA

`via/` holds Monsgeek M1V5 (ISO) layout JSON, imported manually in the VIA app. It is
excluded from `packages` in `justfile`; `just install via` would still stow it, don't
(its empty `.stow-local-ignore` replaces stow's default ignore list, so the JSON files
would be linked into `$HOME`).

## Adding a Package

1. Create a top-level dir mirroring `$HOME` paths.
2. Add it to `packages` in `justfile`; if the app writes runtime files next to its
   config, also add it to the `--no-folding` `case`.
3. Dry-run, then `just install <pkg>`.
4. Add it to the package table and, if it needs a tool, the tool lists in `README.md`.
