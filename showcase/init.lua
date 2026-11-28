-- run from the showcase/ directory: the repo root is one level up
vim.opt.rtp:prepend(vim.fn.fnamemodify(vim.fn.getcwd(), ':h'))
vim.o.termguicolors = true
vim.o.number = true
vim.o.cursorline = true
vim.o.laststatus = 2
vim.o.showmode = false
vim.o.ruler = false
vim.o.shortmess = vim.o.shortmess .. 'IF'
vim.g.accent_label = ''
vim.o.statusline = ' %f%=%{g:accent_label} '
local ns = vim.api.nvim_create_namespace 'demo'

local presets = {
  { accent_color = 'red' },
  { accent_color = 'orange' },
  { accent_color = 'yellow' },
  { accent_color = 'green' },
  { accent_color = 'cyan' },
  { accent_color = 'blue' },
  { accent_color = 'magenta' },
  { accent_color = 'blue', bg = 'light' },
  { custom_accent = '#1ecbe1', harmony = 'triadic', tint = 0.5, float = true },
}

function _G.S(n)
  local cfg = vim.deepcopy(presets[n])
  vim.o.background = cfg.bg or 'dark'
  local label = cfg.custom_accent and ("custom_accent = '%s', harmony = '%s'"):format(cfg.custom_accent, cfg.harmony)
    or ("accent_color = '%s'%s"):format(cfg.accent_color, cfg.bg and ', light' or '')
  vim.g.accent_label = label
  local float = cfg.float
  cfg.bg, cfg.float = nil, nil
  require('accent').setup(cfg)
  vim.cmd.colorscheme 'accent'
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(w).relative ~= '' then
      vim.api.nvim_win_close(w, true)
    end
  end
  vim.diagnostic.reset(ns)
  pcall(vim.treesitter.start, 0, 'c')
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  if float then
    vim.diagnostic.set(ns, 0, {
      { lnum = 10, col = 4, end_col = 11, severity = vim.diagnostic.severity.WARN, message = 'unused result' },
    })
    vim.api.nvim_win_set_cursor(0, { 11, 4 })
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      'int fprintf(FILE *stream, const char *format, ...)',
      '',
      'Write formatted output to stream.',
    })
    vim.bo[buf].filetype = 'c'
    pcall(vim.treesitter.start, buf, 'c')
    vim.api.nvim_open_win(buf, false, {
      relative = 'win',
      row = 12,
      col = 24,
      width = 52,
      height = 3,
      border = 'rounded',
      title = ' hover ',
      style = 'minimal',
    })
  end
end

vim.diagnostic.config { virtual_text = true, signs = false }
for i = 1, #presets do
  vim.keymap.set('n', tostring(i), function()
    S(i)
  end)
end
vim.schedule(function()
  S(1)
end)
