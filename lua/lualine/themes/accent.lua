-- lualine theme: `require('lualine').setup { options = { theme = 'accent' } }`
local p = require('accent').palette()

local function c(fg, bg, bold)
  return { fg = fg[1], bg = bg[1], gui = bold and 'bold' or nil }
end

local b = c(p.fg, p.bg_alt2)
local cc = c(p.fg_dim, p.bg_alt)

local function mode(bg, fg)
  return { a = c(fg or p.fg_inv, bg, true), b = b, c = cc }
end

return {
  normal = mode(p.accent_bg),
  insert = mode(p.bg_inv),
  visual = mode(p.bg_alt2, p.fg_bright),
  replace = mode(p.red_bg, p.fg_bright),
  command = mode(p.accent_bg),
  terminal = mode(p.bg_inv),
  inactive = { a = c(p.fg_dim, p.bg_alt2), b = c(p.fg_dim, p.bg_alt2), c = c(p.fg_dimmer, p.bg_alt) },
}
