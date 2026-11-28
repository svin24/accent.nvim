-- mason-org/mason.nvim
return function(p)
  return {
    MasonNormal = { link = 'NormalFloat' },
    MasonHeader = { fg = p.fg_inv, bg = p.accent_bg, bold = true },
    MasonHeaderSecondary = { fg = p.fg_inv, bg = p.bg_inv, bold = true },
    MasonHighlight = { fg = p.accent },
    MasonHighlightBlock = { fg = p.fg_inv, bg = p.accent_bg },
    MasonHighlightBlockBold = { fg = p.fg_inv, bg = p.accent_bg, bold = true },
    MasonHighlightSecondary = { fg = p.fg_bright },
    MasonHighlightBlockSecondary = { fg = p.fg_inv, bg = p.bg_inv },
    MasonHighlightBlockBoldSecondary = { fg = p.fg_inv, bg = p.bg_inv, bold = true },
    MasonMuted = { fg = p.fg_dimmer },
    MasonMutedBlock = { fg = p.fg, bg = p.bg_alt2 },
    MasonMutedBlockBold = { fg = p.fg_bright, bg = p.bg_alt2, bold = true },
    MasonLink = { link = 'Underlined' },
    MasonError = { link = 'DiagnosticError' },
    MasonWarning = { link = 'DiagnosticWarn' },
  }
end
