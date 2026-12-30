-- Open the focused pane's directory in a tool (keys in keymaps.lua)

local function pane_cwd(ctx)
  -- "process", not "pwd": pwd is empty unless the shell reports its directory
  local p, err = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
  if err ~= nil then error(err, 0) end
  local cwd = p.foreground and p.foreground.cwd
  if not cwd then error("no working directory for this pane", 0) end
  return cwd
end

-- VS Code runs on the Mac, also for remote sessions
rex.action{
  name  = "open_vscode",
  title = "Open in VS Code",
  run   = function(ctx)
    local cwd = pane_cwd(ctx)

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

-- Finder can't browse a remote host, so local sessions only
rex.action{
  name  = "open_finder",
  title = "Open in Finder",
  run   = function(ctx)
    if ctx.server then error("Finder can't open a folder on a remote host", 0) end
    -- "open" alone leaves the window behind Rex, so activate Finder afterwards
    local script = 'open -a Finder "$1" && osascript -e \'tell application "Finder" to activate\''
    local r, err = rex.exec({ "sh", "-c", script, "sh", pane_cwd(ctx) }, { timeout = 20 })
    if r == nil then error(err, 0) end
    if not r.ok then error(r.stderr, 0) end
  end,
}

-- Popups run on the session's host and close when the program exits
local function popup(name, title, command)
  rex.action{
    name  = name,
    title = title,
    run   = function(ctx)
      local _, err = rex.session.new_layer{
        bounds = { 0.05, 0.05, 0.9, 0.9 },
        focus  = true,
        layout = rex.layout.block{
          flavor  = "com.superlogical.terminal.shell",
          options = { command = command, cwd = pane_cwd(ctx) },
        },
      }
      if err ~= nil then error(err, 0) end
    end,
  }
end
popup("open_terminal", "Open Terminal Popup") -- no command: your shell
popup("open_lazygit", "Open in Lazygit", { "lazygit" })
popup("open_neovim", "Open in Neovim", { "nvim", "." })
