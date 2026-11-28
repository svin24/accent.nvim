-- saghen/blink.cmp
return function(p)
  return {
    BlinkCmpMenu = { link = 'Pmenu' },
    BlinkCmpMenuBorder = { link = 'FloatBorder' },
    BlinkCmpMenuSelection = { link = 'PmenuSel' },
    BlinkCmpScrollBarThumb = { link = 'PmenuThumb' },
    BlinkCmpScrollBarGutter = { link = 'PmenuSbar' },
    BlinkCmpLabel = { fg = p.fg },
    BlinkCmpLabelMatch = { fg = p.accent, bold = true },
    BlinkCmpLabelDeprecated = { fg = p.fg_dimmer, strikethrough = true },
    BlinkCmpLabelDetail = { fg = p.fg_dimmer },
    BlinkCmpLabelDescription = { fg = p.fg_dimmer },
    BlinkCmpKind = { fg = p.fg_dim },
    BlinkCmpSource = { fg = p.fg_dimmer },
    BlinkCmpGhostText = { link = 'Comment' },
    BlinkCmpDoc = { link = 'NormalFloat' },
    BlinkCmpDocBorder = { link = 'FloatBorder' },
    BlinkCmpDocSeparator = { link = 'FloatBorder' },
    BlinkCmpDocCursorLine = { link = 'Visual' },
    BlinkCmpSignatureHelp = { link = 'NormalFloat' },
    BlinkCmpSignatureHelpBorder = { link = 'FloatBorder' },
    BlinkCmpSignatureHelpActiveParameter = { link = 'LspSignatureActiveParameter' },
  }
end
