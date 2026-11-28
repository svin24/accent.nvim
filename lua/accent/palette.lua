-- Builds the color palette from the current config and 'background'.
-- Every color is a { gui_hex, cterm_index } pair so highlights work with and
-- without 'termguicolors'.
local color = require 'accent.color'

local M = {}

-- The built-in "bg" shades sit ~0.15 OKLCH lightness below their "fg" shade;
-- the same step is used to derive shades for custom/harmony colors.
local SHADE_STEP = 0.15

local function pair(hex, cterm)
  return { hex, cterm or color.to_cterm(hex) }
end

--- Expands a single hex string into a full accent definition.
M.derive = function(hex)
  local L, C, h = color.hex_to_oklch(hex)
  local bg = color.oklch_to_hex(L - SHADE_STEP, C, h)
  return { fg = hex, bg = bg, ctermfg = color.to_cterm(hex), ctermbg = color.to_cterm(bg) }
end

local function neutrals(light, darken)
  if light then
    local p = {
      fg = pair('#444444', 238),
      fg_bright = pair('#333333', 235),
      fg_dim = pair('#666666', 242),
      fg_dimmer = pair('#888888', 244),
      fg_inv = pair('#ffffff', 231),
      fg_invd = pair('#f0f0f0', 255),
      bg = pair('#f8f8f8', 255),
      bg_alt = pair('#e8e8e8', 254),
      bg_alt2 = pair('#d8d8d8', 253),
      bg_inv = pair('#333333', 236),
    }
    if darken then
      p.fg = pair('#333333', 235)
      p.fg_bright = pair('#222222', 233)
      p.fg_dim = pair('#555555', 240)
      p.fg_dimmer = pair('#777777', 244)
      p.bg = pair('#e8e8e8', 254)
    end
    return p
  end
  local p = {
    fg = pair('#bcbfc4', 250),
    fg_bright = pair('#efefff', 255),
    fg_dim = pair('#999999', 246),
    fg_dimmer = pair('#777777', 244),
    fg_inv = pair('#282c34', 236),
    fg_invd = pair('#181c24', 234),
    bg = pair('#282c34', 236),
    bg_alt = pair('#383c44', 237),
    bg_alt2 = pair('#484c54', 238),
    bg_inv = pair('#cccfd4', 188),
  }
  if darken then
    p.fg = pair('#acafb4', 248)
    p.fg_bright = pair('#dfdfef', 253)
    p.fg_dim = pair('#888888', 244)
    p.fg_dimmer = pair('#666666', 242)
    p.bg = pair('#181c24', 234)
  end
  return p
end

M.build = function(config)
  local colors = config.accent_colors
  local accent = colors[config.accent_color]
  if type(accent) == 'string' then
    accent = M.derive(accent)
  end
  local light = vim.o.background == 'light'
  local p = neutrals(light, config.darken)

  -- Lean the grays towards the accent hue ("monochromatic" backgrounds).
  -- 1.0 gives an OKLCH chroma of 0.02: clearly tinted but still neutral.
  local tint = tonumber(config.tint) or 0
  if tint > 0 then
    local _, _, hue = color.hex_to_oklch(accent.fg)
    for name, c in pairs(p) do
      p[name] = pair(color.tint(c[1], hue, 0.02 * tint))
    end
  end

  -- Text colors: bright shade on dark backgrounds, dark shade on light ones,
  -- then nudged (lightness only) until they reach `min_contrast` against the
  -- background. The hand-picked cterm value is kept unless the color moved.
  local function text(c)
    local hex, cterm = c.fg, c.ctermfg
    if light then
      hex, cterm = c.bg or c.fg, c.ctermbg or c.ctermfg
    end
    local fixed = color.ensure_contrast(hex, p.bg[1], config.min_contrast)
    return pair(fixed, fixed == hex and cterm or nil)
  end

  local function fill(c)
    return pair(c.bg or c.fg, c.ctermbg or c.ctermfg)
  end

  p.accent = text(accent)
  p.accent_bg = fill(accent)

  -- Semantic colors (diagnostics, git, diffs, ...). These are always the
  -- built-in shades, independent of the chosen accent, so red still means error.
  for _, name in ipairs { 'red', 'orange', 'yellow', 'green', 'cyan', 'blue', 'magenta' } do
    p[name] = text(colors[name])
    p[name .. '_bg'] = fill(colors[name])
  end

  -- Secondary/tertiary accents from a color-wheel harmony of the accent.
  if config.harmony then
    local derived = color.harmony(accent.fg, config.harmony)
    if derived[1] then
      p.accent2 = text(M.derive(derived[1]))
    end
    if derived[2] then
      p.accent3 = text(M.derive(derived[2]))
    end
  end

  p.none = 'NONE'
  p.light = light
  return p
end

return M
