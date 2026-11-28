-- lewis6991/gitsigns.nvim
return function(p)
  return {
    GitSignsAdd = { link = 'Added' },
    GitSignsChange = { link = 'Changed' },
    GitSignsDelete = { link = 'Removed' },
    GitSignsTopdelete = { link = 'Removed' },
    GitSignsChangedelete = { link = 'Changed' },
    GitSignsUntracked = { fg = p.fg_dimmer },
    GitSignsAddInline = { fg = p.fg_inv, bg = p.green_bg },
    GitSignsChangeInline = { fg = p.fg_inv, bg = p.cyan_bg },
    GitSignsDeleteInline = { fg = p.fg_inv, bg = p.red_bg },
    GitSignsCurrentLineBlame = { fg = p.fg_dimmer, italic = true },
  }
end
