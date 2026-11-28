-- NeogitOrg/neogit, sindrets/diffview.nvim
return function(p)
  return {
    NeogitBranch = { fg = p.accent, bold = true },
    NeogitBranchHead = { fg = p.accent, bold = true, underline = true },
    NeogitRemote = { fg = p.fg_bright },
    NeogitSectionHeader = { fg = p.fg_bright, bold = true },
    NeogitHunkHeader = { fg = p.fg, bg = p.bg_alt2 },
    NeogitHunkHeaderHighlight = { fg = p.fg_bright, bg = p.bg_alt2, bold = true },
    NeogitDiffContext = { fg = p.fg_dim },
    NeogitDiffContextHighlight = { fg = p.fg, bg = p.bg_alt },
    NeogitDiffAdd = { link = 'Added' },
    NeogitDiffAddHighlight = { fg = p.green, bg = p.bg_alt },
    NeogitDiffDelete = { link = 'Removed' },
    NeogitDiffDeleteHighlight = { fg = p.red, bg = p.bg_alt },
    NeogitChangeModified = { link = 'Changed' },
    NeogitChangeAdded = { link = 'Added' },
    NeogitChangeDeleted = { link = 'Removed' },

    DiffviewFilePanelTitle = { fg = p.accent, bold = true },
    DiffviewFilePanelCounter = { fg = p.fg_dim },
    DiffviewFilePanelFileName = { fg = p.fg },
    DiffviewFolderName = { link = 'Directory' },
    DiffviewFolderSign = { fg = p.fg_dim },
    DiffviewStatusAdded = { link = 'Added' },
    DiffviewStatusModified = { link = 'Changed' },
    DiffviewStatusDeleted = { link = 'Removed' },
    DiffviewStatusUntracked = { fg = p.fg_dim },
    DiffviewFilePanelInsertions = { link = 'Added' },
    DiffviewFilePanelDeletions = { link = 'Removed' },
  }
end
