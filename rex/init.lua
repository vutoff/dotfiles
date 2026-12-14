-- Key bindings carried over from ~/.config/ghostty/config

-- Move focus between panes (Ghostty: goto_split:previous / next)
-- If the current pane is zoomed, the pane that takes focus is zoomed in its
-- place. Rex ends a zoom when focus moves, so the function zooms again.
local function focus_keep_zoom(method)
  return function(ctx, args)
    local zoomed = false
    local view = rex.session.view{}
    if view ~= nil then
      for _, w in ipairs(view.windows or {}) do
        if w.window_id == view.active_window_id then
          zoomed = type(w.tiled_zoomed_block_id) == "string"
        end
      end
    end
    local _, err = rex.session[method]{ wrap = true }
    if err ~= nil then error(err, 0) end
    if zoomed then
      rex.session.zoom_block{ zoom = true }
    end
  end
end

rex.action{
  name  = "focus_previous_keep_zoom",
  title = "Focus Previous Pane, Keep Zoom",
  run   = focus_keep_zoom("focus_previous_pane"),
}
rex.action{
  name  = "focus_next_keep_zoom",
  title = "Focus Next Pane, Keep Zoom",
  run   = focus_keep_zoom("focus_next_pane"),
}

rex.bind("cmd+left", "focus_previous_keep_zoom")
rex.bind("cmd+right", "focus_next_keep_zoom")

-- Resize the focused pane (Ghostty: resize_split:<direction>,10)
-- Ghostty counts pixels. Rex counts percent of the split, so 2 is a small step.
rex.bind("shift+cmd+h", "pane.resize", { direction = "left", amount = 2 })
rex.bind("shift+cmd+j", "pane.resize", { direction = "down", amount = 2 })
rex.bind("shift+cmd+k", "pane.resize", { direction = "up", amount = 2 })
rex.bind("shift+cmd+l", "pane.resize", { direction = "right", amount = 2 })

-- Switch tabs (Ghostty: previous_tab / next_tab)
rex.bind("shift+cmd+left", "client.tab.previous")
rex.bind("shift+cmd+right", "client.tab.next")

-- Quick terminal (Ghostty: toggle_quick_terminal)
rex.bind("cmd+`", "client.quick_terminal.toggle")
