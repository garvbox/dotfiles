-- Rex configuration, migrated from tmux (~/.tmux.conf) and Ghostty.

-- Tab history for ctrl+a ctrl+a (tmux last-window) ---------------------------
-- rex.on doesn't work in init.lua, so these actions track tabs themselves.
-- A switch made another way (cmd+N, mouse, palette, new tab) is noticed on the
-- next run, so only the tab before a run of untracked switches is remembered.
-- History resets when the config reloads; until then it goes to the previous tab.
local tab_history = {}

local function sync_tabs(ctx)
  local view, err = rex.session.view{}
  if view == nil then error(err, 0) end
  local key = ctx.session_id or view.session_id or "default"
  local h = tab_history[key] or {}
  tab_history[key] = h
  if h.current ~= view.active_window_id then
    h.previous, h.current = h.current, view.active_window_id
  end
  return h, view
end

local function step_tab(method)
  return function(ctx)
    sync_tabs(ctx)
    local _, err = rex.session[method]{ wrap = true }
    if err ~= nil then error(err, 0) end
    sync_tabs(ctx)
  end
end

rex.action{
  name = "tab_next_tracked",
  title = "Show Next Tab (tracked)",
  category = "Tab",
  run = step_tab("focus_next_window"),
}

rex.action{
  name = "tab_previous_tracked",
  title = "Show Previous Tab (tracked)",
  category = "Tab",
  run = step_tab("focus_previous_window"),
}

rex.action{
  name = "tab_last",
  title = "Show Last Tab",
  description = "Toggle to the tab you were on before this one, like tmux last-window.",
  category = "Tab",
  run = function(ctx)
    local h, view = sync_tabs(ctx)
    local exists = false
    for _, w in ipairs(view.windows or {}) do
      if w.window_id == h.previous then
        exists = true
        break
      end
    end
    local _, err
    if exists then
      _, err = rex.session.focus_window{ window_id = h.previous }
    else
      -- No usable history (fresh reload, or that tab closed): fall back to the previous tab.
      _, err = rex.session.focus_previous_window{ wrap = true }
    end
    if err ~= nil then error(err, 0) end
    sync_tabs(ctx)
  end,
}

-- tmux prefix ctrl+a ---------------------------------------------------------

-- ~/.tmux.conf:4 bind-key a send-prefix
rex.bind("ctrl+a>a", "pane.send_key", { key = "ctrl+a" })

-- ~/.tmux.conf:5 last-window
rex.bind("ctrl+a>ctrl+a", "tab_last")

-- ~/.tmux.conf:6-7 previous/next window, plus tmux's default p/n (tracked for tab_last)
rex.bind("ctrl+a>ctrl+p", "tab_previous_tracked")
rex.bind("ctrl+a>ctrl+n", "tab_next_tracked")
rex.bind("ctrl+a>p", "tab_previous_tracked")
rex.bind("ctrl+a>n", "tab_next_tracked")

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

rex.bind("repeat/ctrl+p", "tab_previous_tracked")
rex.bind("repeat/ctrl+n", "tab_next_tracked")
rex.bind("repeat/shift+9", "session.previous")
rex.bind("repeat/shift+0", "session.next")
