-- Rex's terminal themes as Neovim colorschemes.
--
-- The palettes in rex_themes_palettes.lua come from Rex.app's themes.json
-- (regenerate with scripts/rex-themes.py). Each colors/rex_<name>.lua calls
-- load('<id>'), so `:colorscheme rex_<name>` picks one.

local M = {}

local function hex_to_rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

-- `amount` of `a` over `b`.
local function blend(a, b, amount)
  local ar, ag, ab = hex_to_rgb(a)
  local br, bg, bb = hex_to_rgb(b)
  local function mix(x, y)
    return math.floor(x * amount + y * (1 - amount) + 0.5)
  end
  return string.format('#%02x%02x%02x', mix(ar, br), mix(ag, bg), mix(ab, bb))
end

local function palette(t)
  local a = t.ansi
  local dark = t.appearance == 'dark'
  local bg, fg = t.background, t.foreground
  -- On a light theme the "bright" ANSI colors are lighter and wash out, so
  -- syntax uses the normal ones for both roles there.
  local function pick(normal, bright)
    return dark and a[bright + 1] or a[normal + 1]
  end
  return {
    dark = dark,
    bg = bg,
    fg = fg,
    bg_dark = blend(dark and '#000000' or '#ffffff', bg, dark and 0.2 or 0.35),
    bg_light = blend(fg, bg, 0.05),
    bg_lighter = blend(fg, bg, 0.1),
    selection = t.selectionBackground or blend(fg, bg, 0.2),
    selection_fg = t.selectionForeground,
    cursor = t.cursor or fg,
    cursor_text = t.cursorText or bg,
    fg_bright = dark and a[16] or blend('#000000', fg, 0.25),
    fg_dim = blend(fg, bg, 0.8),
    comment = blend(fg, bg, 0.5),
    red = a[2],
    green = a[3],
    yellow = a[4],
    blue = a[5],
    magenta = a[6],
    cyan = a[7],
    red_bright = pick(1, 9),
    green_bright = pick(2, 10),
    yellow_bright = pick(3, 11),
    blue_bright = pick(4, 12),
    magenta_bright = pick(5, 13),
    cyan_bright = pick(6, 14),
    diff_add = blend(a[3], bg, 0.15),
    diff_change = blend(a[5], bg, 0.15),
    diff_delete = blend(a[2], bg, 0.15),
    diff_text = blend(a[5], bg, 0.3),
    ansi = a,
  }
end

local function apply(c, name)
  vim.cmd 'highlight clear'
  if vim.fn.exists 'syntax_on' == 1 then
    vim.cmd 'syntax reset'
  end
  vim.o.background = c.dark and 'dark' or 'light'
  vim.o.termguicolors = true
  vim.g.colors_name = name

  local function hl(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- Editor
  hl('Normal', { fg = c.fg, bg = c.bg })
  hl('NormalNC', { fg = c.fg, bg = c.bg })
  hl('NormalFloat', { fg = c.fg, bg = c.bg_light })
  hl('FloatBorder', { fg = c.comment, bg = c.bg_light })
  hl('FloatTitle', { fg = c.green, bg = c.bg_light, bold = true })
  hl('Cursor', { fg = c.cursor_text, bg = c.cursor })
  hl('lCursor', { link = 'Cursor' })
  hl('TermCursor', { link = 'Cursor' })
  hl('CursorLine', { bg = c.bg_light })
  hl('CursorColumn', { bg = c.bg_light })
  hl('ColorColumn', { bg = c.bg_light })
  hl('LineNr', { fg = c.comment })
  hl('CursorLineNr', { fg = c.cursor, bold = true })
  hl('SignColumn', { bg = c.bg })
  hl('FoldColumn', { fg = c.comment, bg = c.bg })
  hl('Folded', { fg = c.fg_dim, bg = c.bg_lighter })
  hl('VertSplit', { fg = c.bg_lighter })
  hl('WinSeparator', { fg = c.bg_lighter })
  hl('EndOfBuffer', { fg = c.bg })
  hl('NonText', { fg = c.bg_lighter })
  hl('Whitespace', { fg = c.bg_lighter })
  hl('SpecialKey', { fg = c.comment })
  hl('Visual', { fg = c.selection_fg, bg = c.selection })
  hl('VisualNOS', { link = 'Visual' })
  hl('Search', { fg = c.bg, bg = c.yellow })
  hl('IncSearch', { fg = c.bg, bg = c.yellow_bright })
  hl('CurSearch', { link = 'IncSearch' })
  hl('Substitute', { fg = c.bg, bg = c.red })
  hl('MatchParen', { fg = c.yellow_bright, bg = c.selection, bold = true })
  hl('Pmenu', { fg = c.fg, bg = c.bg_light })
  hl('PmenuSel', { fg = c.fg_bright, bg = c.selection, bold = true })
  hl('PmenuSbar', { bg = c.bg_lighter })
  hl('PmenuThumb', { bg = c.comment })
  hl('StatusLine', { fg = c.fg, bg = c.bg_lighter })
  hl('StatusLineNC', { fg = c.comment, bg = c.bg_light })
  hl('WildMenu', { link = 'PmenuSel' })
  hl('TabLine', { fg = c.comment, bg = c.bg_light })
  hl('TabLineFill', { bg = c.bg_dark })
  hl('TabLineSel', { fg = c.fg_bright, bg = c.bg, bold = true })
  hl('WinBar', { fg = c.fg_dim, bg = c.bg })
  hl('WinBarNC', { fg = c.comment, bg = c.bg })
  hl('Title', { fg = c.green_bright, bold = true })
  hl('Directory', { fg = c.blue })
  hl('ErrorMsg', { fg = c.red_bright })
  hl('WarningMsg', { fg = c.yellow })
  hl('ModeMsg', { fg = c.green, bold = true })
  hl('MoreMsg', { fg = c.green })
  hl('Question', { fg = c.cyan })
  hl('SpellBad', { sp = c.red, undercurl = true })
  hl('SpellCap', { sp = c.yellow, undercurl = true })
  hl('SpellRare', { sp = c.magenta, undercurl = true })
  hl('SpellLocal', { sp = c.cyan, undercurl = true })

  -- Syntax
  hl('Comment', { fg = c.comment, italic = true })
  hl('Todo', { fg = c.bg, bg = c.yellow, bold = true })
  hl('Constant', { fg = c.magenta })
  hl('String', { fg = c.green })
  hl('Character', { fg = c.green_bright })
  hl('Number', { fg = c.magenta_bright })
  hl('Boolean', { fg = c.magenta_bright })
  hl('Float', { link = 'Number' })
  hl('Identifier', { fg = c.fg })
  hl('Function', { fg = c.blue_bright })
  hl('Statement', { fg = c.red })
  hl('Conditional', { fg = c.red })
  hl('Repeat', { fg = c.red })
  hl('Label', { fg = c.red })
  hl('Operator', { fg = c.cyan })
  hl('Keyword', { fg = c.red })
  hl('Exception', { fg = c.red })
  hl('PreProc', { fg = c.yellow })
  hl('Include', { fg = c.red })
  hl('Define', { fg = c.yellow })
  hl('Macro', { fg = c.yellow })
  hl('PreCondit', { fg = c.yellow })
  hl('Type', { fg = c.yellow_bright })
  hl('StorageClass', { fg = c.red })
  hl('Structure', { fg = c.yellow_bright })
  hl('Typedef', { fg = c.yellow_bright })
  hl('Special', { fg = c.cyan_bright })
  hl('SpecialChar', { fg = c.cyan_bright })
  hl('Tag', { fg = c.blue })
  hl('Delimiter', { fg = c.fg_dim })
  hl('SpecialComment', { fg = c.fg_dim, italic = true })
  hl('Debug', { fg = c.red_bright })
  hl('Underlined', { fg = c.blue, underline = true })
  hl('Error', { fg = c.red_bright })

  -- Diff and git
  hl('DiffAdd', { bg = c.diff_add })
  hl('DiffChange', { bg = c.diff_change })
  hl('DiffDelete', { fg = c.red, bg = c.diff_delete })
  hl('DiffText', { bg = c.diff_text })
  hl('Added', { fg = c.green })
  hl('Changed', { fg = c.blue })
  hl('Removed', { fg = c.red })
  hl('GitSignsAdd', { fg = c.green })
  hl('GitSignsChange', { fg = c.blue })
  hl('GitSignsDelete', { fg = c.red })

  -- Diagnostics and LSP
  hl('DiagnosticError', { fg = c.red_bright })
  hl('DiagnosticWarn', { fg = c.yellow })
  hl('DiagnosticInfo', { fg = c.blue })
  hl('DiagnosticHint', { fg = c.cyan })
  hl('DiagnosticOk', { fg = c.green })
  hl('DiagnosticUnderlineError', { sp = c.red_bright, undercurl = true })
  hl('DiagnosticUnderlineWarn', { sp = c.yellow, undercurl = true })
  hl('DiagnosticUnderlineInfo', { sp = c.blue, undercurl = true })
  hl('DiagnosticUnderlineHint', { sp = c.cyan, undercurl = true })
  hl('DiagnosticVirtualTextError', { fg = c.red, bg = c.diff_delete })
  hl('DiagnosticVirtualTextWarn', { fg = c.yellow, bg = c.bg_light })
  hl('DiagnosticVirtualTextInfo', { fg = c.blue, bg = c.bg_light })
  hl('DiagnosticVirtualTextHint', { fg = c.cyan, bg = c.bg_light })
  hl('LspReferenceText', { bg = c.selection })
  hl('LspReferenceRead', { bg = c.selection })
  hl('LspReferenceWrite', { bg = c.selection, underline = true })
  hl('LspInlayHint', { fg = c.comment, bg = c.bg_light, italic = true })

  -- Treesitter
  hl('@variable', { fg = c.fg })
  hl('@variable.builtin', { fg = c.magenta })
  hl('@variable.parameter', { fg = c.fg_dim, italic = true })
  hl('@variable.member', { fg = c.cyan })
  hl('@property', { fg = c.cyan })
  hl('@field', { fg = c.cyan })
  hl('@parameter', { link = '@variable.parameter' })
  hl('@constant', { fg = c.magenta })
  hl('@constant.builtin', { fg = c.magenta_bright })
  hl('@module', { fg = c.yellow })
  hl('@namespace', { fg = c.yellow })
  hl('@string', { link = 'String' })
  hl('@string.escape', { fg = c.cyan_bright })
  hl('@string.regexp', { fg = c.cyan_bright })
  hl('@number', { link = 'Number' })
  hl('@boolean', { link = 'Boolean' })
  hl('@type', { link = 'Type' })
  hl('@type.builtin', { fg = c.yellow })
  hl('@function', { link = 'Function' })
  hl('@function.builtin', { fg = c.blue })
  hl('@function.method', { fg = c.blue_bright })
  hl('@method', { fg = c.blue_bright })
  hl('@constructor', { fg = c.yellow_bright })
  hl('@keyword', { link = 'Keyword' })
  hl('@keyword.function', { fg = c.red })
  hl('@keyword.return', { fg = c.red, bold = true })
  hl('@operator', { link = 'Operator' })
  hl('@punctuation', { fg = c.fg_dim })
  hl('@punctuation.bracket', { fg = c.fg_dim })
  hl('@punctuation.delimiter', { fg = c.fg_dim })
  hl('@comment', { link = 'Comment' })
  hl('@tag', { fg = c.blue })
  hl('@tag.attribute', { fg = c.yellow })
  hl('@tag.delimiter', { fg = c.comment })
  hl('@attribute', { fg = c.yellow })
  hl('@decorator', { fg = c.yellow })
  hl('@markup.heading', { fg = c.green_bright, bold = true })
  hl('@markup.link', { fg = c.blue, underline = true })
  hl('@markup.raw', { fg = c.cyan })
  hl('@markup.strong', { bold = true })
  hl('@markup.italic', { italic = true })

  -- Telescope
  hl('TelescopeNormal', { fg = c.fg, bg = c.bg_light })
  hl('TelescopeBorder', { fg = c.comment, bg = c.bg_light })
  hl('TelescopePromptBorder', { fg = c.comment, bg = c.bg_light })
  hl('TelescopeResultsBorder', { fg = c.comment, bg = c.bg_light })
  hl('TelescopePreviewBorder', { fg = c.comment, bg = c.bg_light })
  hl('TelescopeSelection', { fg = c.fg_bright, bg = c.selection })
  hl('TelescopeMatching', { fg = c.yellow_bright, bold = true })

  -- Neo-tree
  hl('NeoTreeNormal', { fg = c.fg, bg = c.bg_dark })
  hl('NeoTreeNormalNC', { fg = c.fg, bg = c.bg_dark })
  hl('NeoTreeDirectoryIcon', { fg = c.green })
  hl('NeoTreeDirectoryName', { fg = c.blue })
  hl('NeoTreeGitModified', { fg = c.yellow })
  hl('NeoTreeGitAdded', { fg = c.green })
  hl('NeoTreeGitDeleted', { fg = c.red })

  -- The built-in terminal gets the theme's own 16 colors.
  for i, color in ipairs(c.ansi) do
    vim.g['terminal_color_' .. (i - 1)] = color
  end
end

--- Apply the Rex theme with this id (such as 'juniper-smoke').
function M.load(id, name)
  local t = require('rex_themes_palettes')[id]
  if not t then
    error('no Rex theme named ' .. id)
  end
  apply(palette(t), name or ('rex_' .. id:gsub('-', '_')))
end

return M
