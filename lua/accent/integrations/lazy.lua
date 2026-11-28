-- folke/lazy.nvim
return function(p)
  return {
    LazyNormal = { link = 'NormalFloat' },
    LazyH1 = { fg = p.fg_inv, bg = p.accent_bg, bold = true },
    LazyH2 = { fg = p.fg_bright, bold = true },
    LazyButton = { fg = p.fg, bg = p.bg_alt2 },
    LazyButtonActive = { fg = p.fg_inv, bg = p.accent_bg, bold = true },
    LazySpecial = { fg = p.accent },
    LazyProgressDone = { fg = p.accent, bold = true },
    LazyProgressTodo = { fg = p.fg_dimmer },
    LazyProp = { fg = p.fg_dim },
    LazyValue = { link = 'String' },
    LazyDimmed = { link = 'Comment' },
    LazyReasonPlugin = { fg = p.fg_dim },
    LazyReasonEvent = { fg = p.fg_dim },
    LazyReasonKeys = { fg = p.fg_dim },
    LazyReasonCmd = { fg = p.fg_dim },
    LazyReasonFt = { fg = p.fg_dim },
    LazyReasonStart = { fg = p.fg_dim },
    LazyReasonSource = { fg = p.fg_dim },
    LazyReasonRuntime = { fg = p.fg_dim },
    LazyReasonImport = { fg = p.fg_dim },
    LazyReasonRequire = { fg = p.fg_dim },
    LazyCommit = { fg = p.fg_dim },
    LazyCommitType = { fg = p.fg_bright },
    LazyUrl = { link = 'Underlined' },
  }
end
