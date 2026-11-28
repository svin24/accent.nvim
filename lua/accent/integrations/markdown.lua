-- MeanderingProgrammer/render-markdown.nvim
return function(p)
  local g = {
    RenderMarkdownCode = { bg = p.bg_alt },
    RenderMarkdownCodeInline = { fg = p.accent, bg = p.bg_alt },
    RenderMarkdownBullet = { fg = p.accent },
    RenderMarkdownDash = { fg = p.fg_dimmer },
    RenderMarkdownTableHead = { fg = p.fg_dim },
    RenderMarkdownTableRow = { fg = p.fg_dimmer },
    RenderMarkdownChecked = { fg = p.accent },
    RenderMarkdownUnchecked = { fg = p.fg_dim },
    RenderMarkdownLink = { fg = p.accent },
  }
  for i = 1, 6 do
    g['RenderMarkdownH' .. i] = { fg = i == 1 and p.accent or p.fg_bright, bold = true }
    g['RenderMarkdownH' .. i .. 'Bg'] = { bg = p.bg_alt }
  end
  return g
end
