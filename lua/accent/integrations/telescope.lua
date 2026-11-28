-- nvim-telescope/telescope.nvim
return function(p)
  return {
    TelescopeNormal = { link = 'NormalFloat' },
    TelescopeBorder = { link = 'FloatBorder' },
    TelescopeTitle = { link = 'FloatTitle' },
    TelescopePromptPrefix = { fg = p.accent, bg = p.bg_alt },
    TelescopePromptCounter = { fg = p.fg_dimmer, bg = p.bg_alt },
    TelescopeSelection = { fg = p.fg_bright, bg = p.bg_alt2, bold = true },
    TelescopeSelectionCaret = { fg = p.accent, bg = p.bg_alt2, bold = true },
    TelescopeMultiSelection = { fg = p.accent },
    TelescopeMultiIcon = { fg = p.accent },
    TelescopeMatching = { fg = p.accent, bold = true },
    TelescopePreviewLine = { link = 'Visual' },
    TelescopePreviewMatch = { link = 'Search' },
    TelescopeResultsComment = { link = 'Comment' },
  }
end
