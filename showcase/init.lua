-- Demo config for showcase.tape. Run from the showcase/ directory: the repo
-- root is one level up.
vim.opt.rtp:prepend(vim.fn.fnamemodify(vim.fn.getcwd(), ':h'))
vim.cmd.runtime 'plugin/accent.lua'

vim.o.termguicolors = true
vim.o.background = 'dark'
vim.o.number = true
vim.o.cursorline = true
vim.o.laststatus = 2
vim.o.showmode = false
vim.o.ruler = false
vim.o.shortmess = vim.o.shortmess .. 'IF'

-- right side of the statusline: current accent (+ harmony / tint)
function _G.AccentLabel()
  local c = require('accent').config
  local accent = c.custom_accent or c.accent_color or ''
  local parts = { tostring(accent) }
  if c.harmony then
    parts[#parts + 1] = c.harmony
  end
  if (c.tint or 0) > 0 then
    parts[#parts + 1] = 'tint ' .. c.tint
  end
  return table.concat(parts, '  ')
end
vim.o.statusline = ' %f%=%{v:lua.AccentLabel()} '

require('accent').setup { accent_color = 'orange' }
vim.cmd.colorscheme 'accent'

-- a diagnostic and a hover-style float, so UI colors are visible too
vim.diagnostic.config { virtual_text = true, signs = false }
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    pcall(vim.treesitter.start, 0, 'c')
    local ns = vim.api.nvim_create_namespace 'demo'
    vim.diagnostic.set(ns, 0, {
      { lnum = 10, col = 4, end_col = 11, severity = vim.diagnostic.severity.WARN, message = 'unused result' },
    })
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      'int fprintf(FILE *, const char *, ...)',
      '',
      'Write formatted output to stream.',
    })
    pcall(vim.treesitter.start, buf, 'c')
    vim.api.nvim_open_win(buf, false, {
      relative = 'win',
      row = 12,
      col = 16,
      width = 40,
      height = 3,
      border = 'rounded',
      title = ' hover ',
      style = 'minimal',
    })
  end,
})

-- Full hue sweep at fixed OKLCH lightness/chroma: every step looks equally
-- bright, which is the point of doing it in OKLCH instead of HSL.
function _G.Rainbow(seconds, step)
  local color = require 'accent.color'
  local L, C, h0 = color.hex_to_oklch '#ee9360'
  seconds, step = seconds or 6, step or 4
  local steps = math.floor(360 / step)
  local i = 0
  local timer = vim.uv.new_timer()
  vim.cmd.echo "''"
  timer:start(
    0,
    math.floor(seconds * 1000 / steps),
    vim.schedule_wrap(function()
      i = i + 1
      local hex = color.oklch_to_hex(L, C, (h0 + i * step) % 360)
      require('accent').set { custom_accent = hex, accent_color = vim.NIL }
      vim.api.nvim_echo({ { '' } }, false, {})
      if i >= steps then
        timer:stop()
        timer:close()
      end
    end)
  )
end

-- silent trigger for the tape (a typed :lua command would show up)
vim.keymap.set('n', 'Q', function()
  Rainbow(5, 3)
end)
