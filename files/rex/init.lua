-- Server focus alone can leave Rex.app displaying the old tab.
local function show_tab(session_id, window_id)
  rex.client.queue("session.select", {
    session_id = session_id,
    window_id = window_id,
  })
end

rex.action({
  name = "session_tab",
  title = "Go to Tab in Current Session",
  args = { index = "integer" },
  run = function(ctx, args)
    local session = rex.session.view({ session_id = ctx.session_id })
    local window = session.windows[args.index]
    if window then
      show_tab(ctx.session_id, window.window_id)
    end
  end,
})

for index = 1, 9 do
  rex.bind("cmd+[Digit" .. index .. "]", "session_tab", { index = index })
end

rex.action({
  name = "last_tab",
  title = "Switch to Last Tab",
  run = function(ctx)
    local session = rex.session.view({ session_id = ctx.session_id })
    local previous = rex.call("focus_history.reverse", {
      not_window_id = session.active_window_id,
    })
    if previous and previous.reversed then
      show_tab(previous.session_id, previous.window_id)
    end
  end,
})

rex.bind("cmd+shift+[KeyB]", "last_tab")
