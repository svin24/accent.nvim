-- rcarriga/nvim-notify, folke/noice.nvim, j-hui/fidget.nvim
return function(p)
  local g = {
    -- nvim-notify needs a real background color for its fade animation.
    NotifyBackground = { bg = p.bg },
    NoiceCmdlinePopup = { link = 'NormalFloat' },
    NoiceCmdlinePopupBorder = { link = 'FloatBorder' },
    NoiceCmdlinePopupTitle = { link = 'FloatTitle' },
    NoiceCmdlineIcon = { fg = p.accent },
    NoiceCmdlinePopupBorderSearch = { link = 'FloatBorder' },
    NoiceCmdlineIconSearch = { fg = p.accent },
    NoiceConfirmBorder = { link = 'FloatBorder' },
    NoiceMini = { fg = p.fg_dim, bg = p.bg_alt },
    NoiceLspProgressTitle = { fg = p.fg_dim },
    NoiceLspProgressClient = { fg = p.accent },
    NoiceFormatProgressDone = { fg = p.fg_inv, bg = p.accent_bg },
    NoiceFormatProgressTodo = { fg = p.fg, bg = p.bg_alt2 },
    FidgetTitle = { fg = p.accent, bold = true },
    FidgetTask = { link = 'Comment' },
  }
  local levels = { ERROR = 'Error', WARN = 'Warn', INFO = 'Info', DEBUG = 'Hint', TRACE = 'Hint' }
  for level, diag in pairs(levels) do
    g['Notify' .. level .. 'Border'] = { link = 'Diagnostic' .. diag }
    g['Notify' .. level .. 'Icon'] = { link = 'Diagnostic' .. diag }
    g['Notify' .. level .. 'Title'] = { link = 'Diagnostic' .. diag }
    g['Notify' .. level .. 'Body'] = { link = 'Normal' }
  end
  return g
end
