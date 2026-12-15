-- Rex configuration, migrated from tmux (~/.tmux.conf) and Ghostty.

-- tmux prefix ctrl+a ---------------------------------------------------------

-- ~/.tmux.conf:4 bind-key a send-prefix
rex.bind("ctrl+a>a", "pane.send_key", { key = "ctrl+a" })

-- ~/.tmux.conf:5 last-window; Navigate Back is pane history across sessions, not a toggle
rex.bind("ctrl+a>ctrl+a", "client.navigate.back")
rex.bind("ctrl+a>ctrl+f", "client.navigate.forward")

-- ~/.tmux.conf:6-7 previous/next window, plus tmux's default p/n
rex.bind("ctrl+a>ctrl+p", "client.tab.previous")
rex.bind("ctrl+a>ctrl+n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>n", "client.tab.next")

-- Picker in place of tmux-sessionx (@sessionx-bind 'o'); palette search finds tabs
rex.bind("ctrl+a>o", "client.palette.toggle")

-- ~/.tmux.conf:22-23 splits
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })

-- ~/.tmux.conf:33 new window
rex.bind("ctrl+a>c", "client.tab.new")

-- ~/.tmux.conf:36 choose-tree
rex.bind("ctrl+a>shift+s", "session.switch")

-- ~/.tmux.conf:39-40 previous/next session
rex.bind("ctrl+a>shift+9", "session.previous")
rex.bind("ctrl+a>shift+0", "session.next")

-- ~/.tmux.conf:48-51 pane focus
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- ~/.tmux.conf:61 reload config
rex.bind("ctrl+a>r", "client.config.reload")

-- Repeat mode for tmux `bind -r` bindings ------------------------------------
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("repeat/ctrl+p", "client.tab.previous")
rex.bind("repeat/ctrl+n", "client.tab.next")
rex.bind("repeat/shift+9", "session.previous")
rex.bind("repeat/shift+0", "session.next")
