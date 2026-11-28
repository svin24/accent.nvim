-- Core highlight groups: editor UI, legacy syntax, treesitter, LSP and
-- diagnostics. Plugin specific groups live in accent/integrations/.
local M = {}

M.get = function(p, config)
  local normal_bg = config.no_bg and p.none or p.bg

  local g = {
    -- Editor -----------------------------------------------------------------
    Normal = { fg = p.fg, bg = normal_bg },
    NormalNC = { link = 'Normal' },
    NormalFloat = { fg = p.fg, bg = p.bg_alt },
    FloatBorder = { fg = p.fg_dimmer, bg = p.bg_alt },
    FloatTitle = { fg = p.accent, bg = p.bg_alt, bold = true },
    FloatFooter = { fg = p.fg_dim, bg = p.bg_alt },
    FloatShadow = { bg = p.fg_invd, blend = 80 },
    FloatShadowThrough = { bg = p.fg_invd, blend = 100 },

    StatusLine = config.invert_status and { fg = p.fg_invd, bg = p.accent_bg } or { fg = p.fg_bright, bg = p.accent_bg },
    StatusLineNC = { fg = p.fg_dim, bg = p.bg_alt2 },
    StatusLineTerm = { link = 'StatusLine' },
    StatusLineTermNC = { link = 'StatusLineNC' },
    WinBar = { fg = p.fg_bright, bold = true },
    WinBarNC = { fg = p.fg_dim },
    TabLine = { fg = p.fg_dim, bg = p.bg_alt },
    TabLineFill = { fg = p.fg_dim, bg = p.bg_alt2 },
    TabLineSel = { fg = p.fg_bright, bg = normal_bg, bold = true },

    VertSplit = { fg = p.accent, bg = p.bg_alt },
    WinSeparator = { link = 'VertSplit' },

    LineNr = { fg = p.fg_dimmer },
    LineNrAbove = { link = 'LineNr' },
    LineNrBelow = { link = 'LineNr' },
    CursorLineNr = { fg = p.fg_bright },
    CursorLine = { bg = p.bg_alt },
    CursorColumn = { link = 'CursorLine' },
    ColorColumn = { bg = p.bg_alt },
    SignColumn = { fg = p.fg_dimmer },
    CursorLineSign = { link = 'SignColumn' },
    CursorLineFold = { link = 'FoldColumn' },
    Folded = { fg = p.fg_bright, bg = p.bg_alt },
    FoldColumn = { fg = p.fg_dimmer },
    EndOfBuffer = { link = 'NonText' },
    NonText = { fg = p.fg_dimmer },
    Whitespace = { fg = p.bg_alt2 },
    SpecialKey = { link = 'Comment' },
    Conceal = { fg = p.fg_dim },

    MatchParen = { fg = p.fg_bright, bg = p.bg_alt2, bold = true },
    Visual = { bg = p.bg_alt2 },
    VisualNOS = { link = 'Visual' },
    Search = { fg = p.fg_inv, bg = p.accent_bg },
    CurSearch = { fg = p.fg_inv, bg = p.accent_bg, bold = true, underline = true },
    IncSearch = { link = 'CurSearch' },
    Substitute = { link = 'Search' },
    QuickFixLine = { bg = p.bg_alt2, bold = true },
    Cursor = { fg = p.fg_inv, bg = p.fg },
    lCursor = { link = 'Cursor' },
    CursorIM = { link = 'Cursor' },
    TermCursor = { reverse = true },

    Pmenu = { fg = p.fg_dim, bg = p.bg_alt },
    PmenuSel = { fg = p.accent, bg = p.bg_alt2, bold = true },
    PmenuKind = { fg = p.fg_dimmer, bg = p.bg_alt },
    PmenuKindSel = { fg = p.fg_dim, bg = p.bg_alt2 },
    PmenuExtra = { link = 'PmenuKind' },
    PmenuExtraSel = { link = 'PmenuKindSel' },
    PmenuMatch = { fg = p.accent, bg = p.bg_alt },
    PmenuMatchSel = { fg = p.accent, bg = p.bg_alt2, bold = true },
    PmenuSbar = { bg = p.bg_alt },
    PmenuThumb = { bg = p.bg_alt2 },
    ComplMatchIns = { link = 'Comment' },
    WildMenu = { fg = p.fg_inv, bg = p.bg_inv },

    Title = { fg = p.fg_bright, bold = true },
    Directory = { fg = p.fg_bright },
    Question = { fg = p.accent },
    MoreMsg = { link = 'Question' },
    ModeMsg = { fg = p.fg_bright, bold = true },
    MsgArea = { fg = p.fg },
    MsgSeparator = { link = 'StatusLineNC' },
    ErrorMsg = { link = 'Error' },
    WarningMsg = { fg = p.yellow },
    OkMsg = { fg = p.green },
    StderrMsg = { link = 'ErrorMsg' },
    StdoutMsg = { link = 'MsgArea' },
    NvimInternalError = { fg = p.fg_bright, bg = p.red_bg },
    RedrawDebugNormal = { reverse = true },
    RedrawDebugClear = { bg = p.yellow_bg },
    RedrawDebugComposed = { bg = p.green_bg },
    RedrawDebugRecompose = { bg = p.red_bg },
    SnippetTabstop = { link = 'Visual' },

    SpellBad = { undercurl = true, sp = p.red },
    SpellCap = { undercurl = true, sp = p.blue },
    SpellRare = { undercurl = true, sp = p.magenta },
    SpellLocal = { undercurl = true, sp = p.cyan },

    -- Diffs / VCS ------------------------------------------------------------
    DiffAdd = { fg = p.green },
    DiffDelete = { fg = p.red },
    DiffChange = { bg = p.bg_alt },
    DiffText = { fg = p.fg_bright, bg = p.red_bg },
    DiffTextAdd = { link = 'DiffText' },
    Added = { fg = p.green },
    Changed = { fg = p.cyan },
    Removed = { fg = p.red },
    diffAdded = { link = 'Added' },
    diffRemoved = { link = 'Removed' },
    diffChanged = { link = 'Changed' },
    diffFile = { link = 'Title' },
    diffLine = { link = 'Special' },

    -- Legacy syntax (mostly monochrome, the accent marks literals) ----------
    Comment = { fg = p.fg_dimmer },
    String = { fg = p.accent },
    Special = { fg = p.accent },
    Type = { fg = p.fg_bright },
    PreProc = { fg = p.fg_dim },
    Underlined = { underline = true },
    Error = { fg = p.fg_bright, bg = p.red_bg },
    Todo = { fg = p.fg_bright, bold = true },
    Ignore = { fg = p.fg_dimmer },
    -- plain text inside code: foreground only. Linking these to Normal would
    -- also paint Normal's background over floats, CursorLine and Visual.
    Identifier = { fg = p.fg },
    Operator = { fg = p.fg },
    Delimiter = { fg = p.fg },
    Bold = { bold = true },
    Italic = { italic = true },
  }

  local links = {
    Macro = 'PreProc',
    Include = 'PreProc',
    Define = 'PreProc',
    PreCondit = 'PreProc',
    Statement = 'Type',
    Keyword = 'Statement',
    Conditional = 'Statement',
    Repeat = 'Statement',
    Label = 'Statement',
    Exception = 'Statement',
    Constant = 'Type',
    Boolean = 'Constant',
    Float = 'Number',
    Function = 'Type',
    StorageClass = 'Type',
    Structure = 'Type',
    Typedef = 'Type',
    Number = 'String',
    Character = 'String',
    SpecialChar = 'Special',
    SpecialComment = 'Special',
    Tag = 'Special',
    Debug = 'Special',
    xmlAttrib = 'Identifier',
    sqlKeyword = 'Type',

    -- Treesitter -------------------------------------------------------------
    ['@variable'] = 'Identifier',
    ['@variable.builtin'] = 'Type',
    ['@variable.parameter'] = 'Identifier',
    ['@variable.member'] = 'Identifier',
    ['@property'] = 'Identifier',
    ['@constant'] = 'Constant',
    ['@constant.builtin'] = 'Constant',
    ['@constant.macro'] = 'Macro',
    ['@module'] = 'Type',
    ['@label'] = 'Label',
    ['@string'] = 'String',
    ['@string.escape'] = 'SpecialChar',
    ['@string.special'] = 'Special',
    ['@string.special.url'] = 'Underlined',
    ['@character'] = 'Character',
    ['@number'] = 'Number',
    ['@boolean'] = 'Boolean',
    ['@type'] = 'Type',
    ['@type.builtin'] = 'Type',
    ['@attribute'] = 'PreProc',
    ['@function'] = 'Function',
    ['@function.builtin'] = 'Function',
    ['@function.macro'] = 'Macro',
    ['@constructor'] = 'Type',
    ['@operator'] = 'Operator',
    ['@keyword'] = 'Keyword',
    ['@keyword.directive'] = 'PreProc',
    ['@keyword.import'] = 'Include',
    ['@punctuation'] = 'Delimiter',
    ['@punctuation.delimiter'] = 'Delimiter',
    ['@punctuation.bracket'] = 'Delimiter',
    ['@punctuation.special'] = 'Special',
    ['@comment'] = 'Comment',
    ['@comment.documentation'] = 'Comment',
    ['@tag'] = 'Type',
    ['@tag.builtin'] = 'Type',
    ['@tag.attribute'] = 'Identifier',
    ['@tag.delimiter'] = 'PreProc',
    ['@markup.heading'] = 'Title',
    ['@markup.raw'] = 'String',
    ['@markup.link'] = 'Special',
    ['@markup.link.url'] = 'Underlined',
    ['@markup.list'] = 'Special',
    ['@markup.quote'] = 'Comment',
    ['@diff.plus'] = 'Added',
    ['@diff.minus'] = 'Removed',
    ['@diff.delta'] = 'Changed',

    -- LSP --------------------------------------------------------------------
    LspReferenceRead = 'LspReferenceText',
    LspReferenceWrite = 'LspReferenceText',
    LspReferenceTarget = 'LspReferenceText',
    LspCodeLens = 'Comment',
    LspCodeLensSeparator = 'Comment',
    ['@lsp.type.variable'] = '@variable',
    ['@lsp.type.parameter'] = '@variable.parameter',
    ['@lsp.type.property'] = '@property',
    ['@lsp.type.namespace'] = '@module',
    ['@lsp.type.comment'] = '@comment',
  }
  for name, target in pairs(links) do
    g[name] = { link = target }
  end

  -- Harmony accents (opt-in via `harmony`): functions get the secondary
  -- accent, numbers/booleans/builtin constants the tertiary one.
  if p.accent2 then
    g.Function = { fg = p.accent2 }
  end
  if p.accent3 then
    g.Number = { fg = p.accent3 }
    g.Boolean = { link = 'Number' }
    g['@constant.builtin'] = { link = 'Number' }
  end

  -- Markup / LSP / diagnostics with attributes --------------------------------
  g['@markup.strong'] = { bold = true }
  g['@markup.italic'] = { italic = true }
  g['@markup.strikethrough'] = { strikethrough = true }
  g['@markup.underline'] = { underline = true }
  g['@comment.todo'] = { fg = p.fg_inv, bg = p.accent_bg, bold = true }
  g['@comment.note'] = { fg = p.fg_inv, bg = p.cyan_bg, bold = true }
  g['@comment.warning'] = { fg = p.fg_inv, bg = p.yellow_bg, bold = true }
  g['@comment.error'] = { fg = p.fg_bright, bg = p.red_bg, bold = true }
  g['@lsp.mod.deprecated'] = { strikethrough = true }
  g.LspReferenceText = { bg = p.bg_alt2 }
  g.LspInlayHint = { fg = p.fg_dimmer, italic = true }
  g.LspSignatureActiveParameter = { fg = p.accent, bold = true, underline = true }

  local diag = { Error = p.red, Warn = p.yellow, Info = p.cyan, Hint = p.blue, Ok = p.green }
  for kind, color in pairs(diag) do
    g['Diagnostic' .. kind] = { fg = color }
    g['DiagnosticUnderline' .. kind] = { undercurl = true, sp = color }
    g['DiagnosticVirtualText' .. kind] = { fg = color }
    g['DiagnosticVirtualLines' .. kind] = { fg = color }
    g['DiagnosticFloating' .. kind] = { fg = color, bg = p.bg_alt }
    g['DiagnosticSign' .. kind] = { fg = color }
  end
  g.DiagnosticUnnecessary = { fg = p.fg_dimmer }
  g.DiagnosticDeprecated = { strikethrough = true, sp = p.red }

  return g
end

return M
