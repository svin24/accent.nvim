-- hrsh7th/nvim-cmp
return function(p)
  return {
    CmpItemAbbr = { fg = p.fg },
    CmpItemAbbrMatch = { fg = p.accent, bold = true },
    CmpItemAbbrMatchFuzzy = { fg = p.accent },
    CmpItemAbbrDeprecated = { fg = p.fg_dimmer, strikethrough = true },
    CmpItemKind = { fg = p.fg_dim },
    CmpItemMenu = { fg = p.fg_dimmer },
    CmpGhostText = { link = 'Comment' },
  }
end
