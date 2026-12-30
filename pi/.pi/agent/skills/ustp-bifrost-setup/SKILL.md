---
name: ustp-bifrost-setup
description: Sync the USTP Bifrost models in the pi and opencode configs of ~/.dotfiles with the live status page and Bifrost. Use when asked to set up, update or check the USTP or Bifrost models.
---

# USTP Bifrost setup

`~/.dotfiles/scripts/ustp-bifrost-sync` does the sync. Don't edit model entries by hand.
The three config files, relative to `~/.dotfiles`:

- `pi/.pi/agent/models.json`
- `pi/.pi/agent/settings.json`
- `opencode/.config/opencode/opencode.json`

## Steps

1. `git -C ~/.dotfiles status --short` on the three files. If one has uncommitted changes,
   show them and ask before going on.
2. Run `~/.dotfiles/scripts/ustp-bifrost-sync`. It loads `.zsh_secrets` itself: never print
   or read the values in there. It needs the VPN. On an error it writes nothing: report it
   and stop.
3. Read `git diff` for the three files and `jq empty` each changed one. For removed models,
   search the repo for other mentions (`git grep <name>`).
4. Lines starting `needs attention` or `retirement announced` go in the report. On a
   `WARNING` about a default model, ask which model to use instead (suggest the listed
   replacement), then change pi's `defaultModel` or opencode's `model`.
5. If `opencode.json` changed, restart the opencode service so it drops its cached config:

   ```sh
   zsh -c 'source ~/.config/zsh/.zsh_secrets; opencode service restart'
   ```

   If you are running inside opencode, don't: tell the user to do it, it ends the session.
6. Check that `opencode models` and `pi --list-models` (same `zsh -c` form) show the
   expected models.
7. Report what changed. If nothing did, say so and stop. Otherwise propose a commit
   (`fix(pi,opencode): ...`) and wait for approval.
