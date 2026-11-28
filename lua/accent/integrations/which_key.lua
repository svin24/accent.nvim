-- folke/which-key.nvim
return function(p)
  return {
    WhichKey = { fg = p.accent },
    WhichKeyGroup = { fg = p.fg_bright },
    WhichKeyDesc = { fg = p.fg },
    WhichKeySeparator = { fg = p.fg_dimmer },
    WhichKeyValue = { link = 'Comment' },
    WhichKeyNormal = { link = 'NormalFloat' },
    WhichKeyBorder = { link = 'FloatBorder' },
    WhichKeyTitle = { link = 'FloatTitle' },
  }
end
