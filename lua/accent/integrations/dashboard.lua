-- nvimdev/dashboard-nvim, goolord/alpha-nvim
return function(p)
  return {
    DashboardHeader = { fg = p.accent },
    DashboardFooter = { link = 'Comment' },
    DashboardDesc = { fg = p.fg },
    DashboardKey = { fg = p.accent, bold = true },
    DashboardIcon = { fg = p.accent },
    DashboardShortCut = { fg = p.accent },
    DashboardProjectTitle = { link = 'Title' },
    DashboardMruTitle = { link = 'Title' },
    AlphaHeader = { fg = p.accent },
    AlphaButtons = { fg = p.fg },
    AlphaShortcut = { fg = p.accent, bold = true },
    AlphaFooter = { link = 'Comment' },
  }
end
