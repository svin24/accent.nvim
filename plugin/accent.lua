-- :Accent command for changing accent.nvim at runtime.
if vim.g.loaded_accent then
  return
end
vim.g.loaded_accent = true

local toggles = { bg = 'no_bg', darken = 'darken', status = 'invert_status' }
local NIL = vim.NIL -- marks an option to unset

local function harmonies()
  local names = vim.tbl_keys(require('accent.color').harmonies)
  table.insert(names, 'monochromatic')
  table.sort(names)
  return names
end

local function notify(msg, level)
  vim.notify('accent.nvim: ' .. msg, level or vim.log.levels.INFO)
end

local function status()
  local c = require('accent').config
  local custom = type(c.custom_accent) == 'table' and c.custom_accent.fg or c.custom_accent
  local parts = { 'accent ' .. (custom or c.accent_color) }
  if c.harmony then
    parts[#parts + 1] = 'harmony ' .. c.harmony
  end
  if (c.tint or 0) > 0 then
    parts[#parts + 1] = 'tint ' .. c.tint
  end
  if c.no_bg then
    parts[#parts + 1] = 'transparent bg'
  end
  if c.darken then
    parts[#parts + 1] = 'darken'
  end
  if c.invert_status then
    parts[#parts + 1] = 'inverted status'
  end
  if c.terminal_palette then
    parts[#parts + 1] = require('accent.terminal').colors and 'terminal palette' or 'terminal palette (no answer)'
  end
  return table.concat(parts, ', ')
end

local function run(opts)
  local accent = require 'accent'
  local args = opts.fargs
  local cmd, arg = args[1], args[2]

  if not cmd then
    return notify(status())
  end

  if cmd:match '^#%x%x%x%x%x%x$' then
    accent.set { custom_accent = cmd, accent_color = NIL }
  elseif vim.tbl_contains(accent.color_order, cmd) then
    accent.set { accent_color = cmd, custom_accent = NIL }
  elseif cmd == 'random' then
    local current, choices = accent.config.accent_color, {}
    for _, name in ipairs(accent.color_order) do
      if name ~= current then
        choices[#choices + 1] = name
      end
    end
    math.randomseed(vim.uv.hrtime())
    accent.set { accent_color = choices[math.random(#choices)], custom_accent = NIL }
  elseif cmd == 'terminal' then
    require('accent.terminal').colors = nil -- ask again, the theme may have changed
    accent.set { terminal_palette = true, accent_color = NIL, custom_accent = NIL, auto_cwd_color = false }
    if not require('accent.terminal').colors then
      notify("the terminal didn't report its colors, using the built-in ones", vim.log.levels.WARN)
    end
  elseif cmd == 'harmony' then
    if arg == 'off' or arg == 'none' then
      accent.set { harmony = NIL }
    elseif arg and vim.tbl_contains(harmonies(), arg) then
      accent.set { harmony = arg }
    else
      return notify('harmony needs one of: off, ' .. table.concat(harmonies(), ', '), vim.log.levels.ERROR)
    end
  elseif cmd == 'tint' then
    local n = tonumber(arg)
    if not n or n < 0 or n > 1 then
      return notify('tint needs a number from 0 to 1', vim.log.levels.ERROR)
    end
    accent.set { tint = n }
  elseif cmd == 'toggle' then
    local opt = toggles[arg or '']
    if not opt then
      return notify('toggle needs one of: ' .. table.concat(vim.tbl_keys(toggles), ', '), vim.log.levels.ERROR)
    end
    accent.set { [opt] = not accent.config[opt] }
  else
    return notify(('unknown argument %q, try :Accent <Tab>'):format(cmd), vim.log.levels.ERROR)
  end
  notify(status())
end

local function complete(arglead, cmdline)
  local args = vim.split(cmdline, '%s+', { trimempty = true })
  local n = #args + (cmdline:match '%s$' and 1 or 0)
  local items
  if n <= 2 then
    items = vim.list_extend(vim.deepcopy(require('accent').color_order), { 'random', 'terminal', 'harmony', 'tint', 'toggle' })
  elseif args[2] == 'harmony' then
    items = vim.list_extend({ 'off' }, harmonies())
  elseif args[2] == 'toggle' then
    items = vim.tbl_keys(toggles)
    table.sort(items)
  elseif args[2] == 'tint' then
    items = { '0', '0.25', '0.5', '0.75', '1' }
  else
    return {}
  end
  return vim.tbl_filter(function(s)
    return vim.startswith(s, arglead)
  end, items)
end

vim.api.nvim_create_user_command('Accent', run, {
  nargs = '*',
  complete = complete,
  desc = 'accent.nvim: change accent, harmony, tint, ... (no args: show current)',
})
