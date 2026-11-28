local M = {}

local color_order = { 'red', 'orange', 'green', 'yellow', 'blue', 'magenta', 'cyan' }

-- Every module in lua/accent/integrations/. All are enabled by default; set
-- e.g. `integrations = { telescope = false }` to skip one.
M.integrations = {
  'blink',
  'cmp',
  'dap',
  'dashboard',
  'editing',
  'explorers',
  'fzf',
  'git',
  'gitsigns',
  'lazy',
  'markdown',
  'mason',
  'mini',
  'notify',
  'snacks',
  'telescope',
  'which_key',
}

local defaults = {
  accent_colors = {
    red = { fg = '#e06c75', bg = '#b04c55', ctermfg = 167, ctermbg = 131 },
    orange = { fg = '#ee9360', bg = '#b66930', ctermfg = 173, ctermbg = 166 },
    green = { fg = '#98c379', bg = '#689349', ctermfg = 149, ctermbg = 107 },
    yellow = { fg = '#e5c07b', bg = '#a5803b', ctermfg = 179, ctermbg = 136 },
    blue = { fg = '#61afe7', bg = '#3876af', ctermfg = 74, ctermbg = 67 },
    magenta = { fg = '#c688cd', bg = '#965498', ctermfg = 176, ctermbg = 133 },
    cyan = { fg = '#56b6c2', bg = '#3696a2', ctermfg = 73, ctermbg = 30 },
  },
  accent_color = nil,
  -- a '#rrggbb' string (the other shades are derived) or { fg, bg, ctermfg, ctermbg }
  custom_accent = nil,
  -- derive extra accents from the main one using a color-wheel harmony:
  -- 'complementary', 'split', 'analogous', 'triadic', 'tetradic', 'square', 'monochromatic'
  harmony = nil,
  -- 0..1, how much the grays lean towards the accent hue
  tint = 0,
  -- minimum WCAG contrast ratio of colored text against the background (false to disable)
  min_contrast = 4.5,
  auto_cwd_color = false,
  -- take red/green/yellow/blue/magenta/cyan from the terminal's ANSI palette
  -- (asked with OSC 4 at startup). Without accent_color, the accent becomes
  -- the most saturated of them. Falls back to the built-in colors in GUIs or
  -- terminals that don't answer.
  terminal_palette = false,
  darken = false,
  invert_status = false,
  no_bg = false,
  -- set vim.g.terminal_color_0..15 for :terminal buffers
  terminal_colors = true,
  integrations = {},
  -- table of groups, or function(palette, config) returning one; applied last
  overrides = {},
}

M.config = vim.deepcopy(defaults)
local resolved = false

M.setup = function(config)
  config = config or {}
  -- `accent_darken` was the name documented in older READMEs
  if config.accent_darken ~= nil and config.darken == nil then
    config.darken = config.accent_darken
  end
  -- what the user asked for, before defaults/resolution; M.set() builds on it
  M.user_config = vim.deepcopy(config)
  M.config = vim.tbl_deep_extend('force', vim.deepcopy(defaults), config)
  local cfg = M.config

  local term_colors
  if cfg.terminal_palette then
    local term = require 'accent.terminal'
    term.query(100, function()
      -- the terminal answered after startup: redo setup with its colors
      M.setup(config)
      if vim.g.colors_name == 'accent' then
        vim.cmd.colorscheme 'accent'
      end
    end)
    term_colors = term.colors
    for name, hex in pairs(term_colors or {}) do
      cfg.accent_colors[name] = require('accent.palette').derive(hex)
    end
  end

  -- Priority: Custom Color -> Accent Color -> CWD Color -> Terminal Color -> Random Accent Color
  if cfg.custom_accent then
    cfg.accent_colors.custom = cfg.custom_accent
    cfg.accent_color = 'custom'
  end

  if cfg.accent_color and not cfg.accent_colors[cfg.accent_color] then
    vim.notify(('accent.nvim: unknown accent_color %q, expected one of: %s'):format(cfg.accent_color, table.concat(color_order, ', ')), vim.log.levels.WARN)
    cfg.accent_color = nil
  end

  if cfg.harmony and cfg.harmony ~= 'monochromatic' and not require('accent.color').harmonies[cfg.harmony] then
    vim.notify(('accent.nvim: unknown harmony %q'):format(cfg.harmony), vim.log.levels.WARN)
    cfg.harmony = nil
  end

  if not cfg.accent_color and cfg.auto_cwd_color then
    local hash = M.fnv1a(vim.fn.getcwd())
    cfg.accent_color = color_order[(hash % #color_order) + 1]
  end

  if not cfg.accent_color and term_colors then
    -- the most saturated (highest OKLCH chroma) terminal color
    local color, best = require 'accent.color', -1
    for name, hex in pairs(term_colors) do
      local _, chroma = color.hex_to_oklch(hex)
      if chroma > best then
        cfg.accent_color, best = name, chroma
      end
    end
  end

  if not cfg.accent_color then
    math.randomseed(os.time())
    cfg.accent_color = color_order[math.random(1, #color_order)]
  end

  resolved = true
end

--- Changes some options at runtime, keeping the rest of the current config,
--- and reloads the colorscheme. Used by the :Accent command.
--- Example: require('accent').set { harmony = 'triadic' }
M.set = function(changes)
  local config = vim.deepcopy(M.user_config or {})
  for k, v in pairs(changes) do
    if v == vim.NIL then
      config[k] = nil
    else
      config[k] = v
    end
  end
  M.setup(config)
  vim.cmd.colorscheme 'accent'
end

M.color_order = color_order

-- Returns the palette for the current config and 'background'. Useful for
-- styling plugins that take colors directly (bufferline, heirline, ...).
M.palette = function()
  if not resolved then
    M.setup(M.config)
  end
  return require('accent.palette').build(M.config)
end

local function set_terminal_colors(p)
  local order = { p.fg_inv, p.red, p.green, p.yellow, p.blue, p.magenta, p.cyan, p.fg }
  for i, c in ipairs(order) do
    vim.g['terminal_color_' .. (i - 1)] = c[1]
    vim.g['terminal_color_' .. (i + 7)] = c[1]
  end
  vim.g.terminal_color_8 = p.fg_dimmer[1]
  vim.g.terminal_color_15 = p.fg_bright[1]
end

M.load = function()
  if vim.g.colors_name then
    vim.cmd.hi 'clear'
  end
  if vim.fn.exists 'syntax_on' == 1 then
    vim.cmd.syntax 'reset'
  end
  vim.g.colors_name = 'accent'

  local cfg = M.config
  local p = M.palette()
  local resolve = require('accent.util').resolve

  local groups = require('accent.groups').get(p, cfg)
  for _, name in ipairs(M.integrations) do
    if cfg.integrations[name] ~= false then
      groups = vim.tbl_extend('force', groups, require('accent.integrations.' .. name)(p, cfg))
    end
  end

  local overrides = cfg.overrides
  if type(overrides) == 'function' then
    overrides = overrides(p, cfg)
  end
  groups = vim.tbl_extend('force', groups, overrides or {})

  for group, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, group, resolve(spec))
  end

  if cfg.terminal_colors then
    set_terminal_colors(p)
  end
end

-- Utility functions
-- Lua5.1 has no bitwise XOR operations
M.bxor = function(a, b)
  local result = 0
  local bitval = 1
  while a > 0 or b > 0 do
    local abit = a % 2
    local bbit = b % 2
    if abit ~= bbit then
      result = result + bitval
    end
    a = math.floor(a / 2)
    b = math.floor(b / 2)
    bitval = bitval * 2
  end
  return result
end

M.fnv1a = function(str)
  local hash = 2166136261
  for i = 1, #str do
    local c = str:byte(i)
    hash = M.bxor(hash, c)
    hash = hash * 16777619 % 2 ^ 32
  end
  return hash
end

return M
