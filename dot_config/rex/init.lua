-- Rex configuration migrated from tmux and Ghostty.

-- tmux repeat-mode scaffolding (`bind -r`)
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+space>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

-- tmux: ~/.config/tmux/tmux.conf
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")

rex.bind("ctrl+space>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+space>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+space>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+space>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })

-- Ghostty: ~/.config/ghostty/config
rex.bind("shift+cmd+d", "pane.split", { direction = "right" })
rex.bind("shift+cmd+a", "pane.split", { direction = "left" })
rex.bind("shift+cmd+w", "pane.split", { direction = "up" })
rex.bind("shift+cmd+s", "pane.split", { direction = "down" })
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+l", "pane.focus", { direction = "right" })
