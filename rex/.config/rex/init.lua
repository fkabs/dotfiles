-- Migrated from ~/.config/tmux/tmux.conf (prefix ctrl+space)
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>l", "pane.focus", { direction = "right" })

-- Open VS Code in the focused pane's directory. Runs on the Mac, also for remote sessions.
rex.action{
  name  = "open_vscode",
  title = "Open in VS Code",
  run   = function(ctx)
    -- "process", not "pwd": pwd is empty unless the shell reports its directory
    local p, err = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    if err ~= nil then error(err, 0) end
    local cwd = p.foreground and p.foreground.cwd
    if not cwd then error("no working directory for this pane", 0) end

    -- login shell: Rex's own PATH has no Homebrew, so no `code`
    local argv = { "zsh", "-lc", 'code "$@"', "code" }
    if ctx.server then -- set only when the session is on another host
      table.insert(argv, "--remote")
      table.insert(argv, "ssh-remote+" .. ctx.server)
      -- VS Code can't stat a remote path and takes a dotted name (.dotfiles) for a file,
      -- unless it ends in a slash
      if cwd ~= "/" then cwd = cwd .. "/" end
    end
    table.insert(argv, cwd)

    local r, exec_err = rex.exec(argv, { timeout = 20 })
    if r == nil then error(exec_err, 0) end
    if not r.ok then error(r.stderr, 0) end
  end,
}
rex.bind("ctrl+space>e", "open_vscode")
