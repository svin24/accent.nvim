-- Reads the terminal emulator's ANSI palette with OSC 4 queries, the same
-- mechanism Nvim uses (OSC 11) to guess 'background'. Terminals answer each
-- query with `ESC ] 4 ; N ; rgb:RRRR/GGGG/BBBB`, followed by the answer to a
-- DSR request we append; once the DSR answer arrives every color answer that
-- is coming has arrived too.
local M = {}

-- ANSI slot of each named accent color
M.slots = { red = 1, green = 2, yellow = 3, blue = 4, magenta = 5, cyan = 6 }

--- name -> '#rrggbb' once the terminal answered, nil before/without an answer
M.colors = nil

local function component(hex)
  -- 1 to 4 hex digits, scaled to 0..255
  local v = tonumber(hex, 16)
  return v and math.floor(v / (16 ^ #hex - 1) * 255 + 0.5)
end

local function parse(seq)
  local slot, r, g, b = seq:match '^\027%]4;(%d+);rgb:(%x+)/(%x+)/(%x+)'
  if not slot then
    return nil
  end
  r, g, b = component(r), component(g), component(b)
  if r and g and b then
    return tonumber(slot), ('#%02x%02x%02x'):format(r, g, b)
  end
end

local function send(s)
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(s)
  else
    io.stdout:write(s)
  end
end

local pending = false

--- Queries the palette. Waits up to `timeout` ms so the first draw already
--- uses the terminal's colors; if the answer comes later, `on_late` is called.
--- @return boolean answered within the timeout
M.query = function(timeout, on_late)
  if M.colors then
    return true
  end
  -- GUIs (Neovide, ...) and headless sessions have no terminal to ask
  if vim.g.neovide or #vim.api.nvim_list_uis() == 0 or pending then
    return false
  end
  pending = true

  local got, waiting = {}, true
  vim.api.nvim_create_autocmd('TermResponse', {
    group = vim.api.nvim_create_augroup('accent.terminal', { clear = true }),
    desc = 'accent.nvim: read the terminal ANSI palette',
    callback = function(ev)
      local seq = type(ev.data) == 'table' and ev.data.sequence or ev.data or vim.v.termresponse
      if type(seq) ~= 'string' then
        return false
      end
      if seq:match '^\027%[0n$' then
        pending = false
        local colors = {}
        for name, slot in pairs(M.slots) do
          colors[name] = got[slot]
        end
        if next(colors) then
          M.colors = colors
          if not waiting and on_late then
            on_late()
          end
        end
        return true -- done, delete the autocmd
      end
      local slot, hex = parse(seq)
      if slot then
        got[slot] = hex
      end
      return false
    end,
  })

  local q = {}
  for _, slot in pairs(M.slots) do
    q[#q + 1] = ('\027]4;%d;?\027\\'):format(slot)
  end
  send(table.concat(q) .. '\027[5n')

  vim.wait(timeout or 100, function()
    return M.colors ~= nil or not pending
  end, 1)
  waiting = false
  return M.colors ~= nil
end

return M
