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

local function is_blocked(pane)
  local status = rex.call("block.method", {
    method = "program_status",
    session_id = pane.session_id,
    block_id = pane.block.block_id,
  })
  for _, record in ipairs(status and status.records or {}) do
    if record.state == "blocked" then
      return true
    end
  end
  return false
end

rex.action({
  name = "next_blocked",
  title = "Go to Next Agent Waiting for Input",
  run = function(ctx)
    local sessions = rex.call("session.attach_all", { event_scope = "session" })
    local panes, current = {}, 0
    for _, session in ipairs(sessions and sessions.sessions or {}) do
      local id = session.session_id
      local list = rex.call("session.list_blocks", { session_id = id })
      for _, block in ipairs(list and list.blocks or {}) do
        if block.placement == "placed" then
          if block.block_id == ctx.block_id then
            current = #panes
          elseif block.creator_name == "com.superlogical.terminal" then
            table.insert(panes, { session_id = id, block = block })
          end
        end
      end
    end

    for offset = 1, #panes do
      local pane = panes[(current + offset - 1) % #panes + 1]
      if is_blocked(pane) then
        local focused = rex.call("session.focus_block", {
          session_id = pane.session_id,
          block_id = pane.block.block_id,
        })
        if focused then
          show_tab(pane.session_id, pane.block.window_id)
          return
        end
      end
    end
  end,
})

rex.bind("cmd+shift+[Period]", "next_blocked")
