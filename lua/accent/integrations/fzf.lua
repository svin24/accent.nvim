-- ibhagwan/fzf-lua
return function(p)
  return {
    FzfLuaNormal = { link = 'NormalFloat' },
    FzfLuaBorder = { link = 'FloatBorder' },
    FzfLuaTitle = { link = 'FloatTitle' },
    FzfLuaCursorLine = { link = 'Visual' },
    FzfLuaHeaderBind = { fg = p.accent },
    FzfLuaHeaderText = { fg = p.fg_dim },
    FzfLuaPathColNr = { fg = p.fg_dimmer },
    FzfLuaPathLineNr = { fg = p.fg_dimmer },
    FzfLuaBufName = { fg = p.fg_bright },
    FzfLuaBufNr = { fg = p.fg_dimmer },
    FzfLuaFzfMatch = { fg = p.accent, bold = true },
    FzfLuaFzfPrompt = { fg = p.accent },
    FzfLuaFzfPointer = { fg = p.accent },
    FzfLuaFzfMarker = { fg = p.accent },
    FzfLuaLiveSym = { fg = p.accent },
  }
end
