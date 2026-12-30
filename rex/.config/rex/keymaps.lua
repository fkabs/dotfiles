-- prefix: ctrl+space
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+space>t", "open_terminal")

-- prefix + alt: open the focused pane's directory in a tool (actions.lua)
rex.bind("ctrl+space>alt+e", "open_vscode")
rex.bind("ctrl+space>alt+g", "open_lazygit")
rex.bind("ctrl+space>alt+o", "open_finder")
rex.bind("ctrl+space>alt+v", "open_neovim")
