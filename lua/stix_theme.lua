-- Stix (https://github.com/GhostVox/Stix) as Neovim colorschemes.
--
-- themes/stix.json is an unmodified copy of that repo's themes/subliminal-zed.json,
-- so syncing with Stix only means replacing it (see scripts/sync-stix.sh).
-- colors/stix*.lua call load(), so `:colorscheme stix` (or stix_transparent,
-- stix_light) picks one.

local M = {}

local variants = {
  stix = 'Stix Dark',
  stix_transparent = 'Stix Dark Transparent',
  stix_light = 'Stix Light',
}

local function read_theme(name)
  local path = vim.fn.stdpath 'config' .. '/themes/stix.json'
  local family = vim.json.decode(table.concat(vim.fn.readfile(path), '\n'), { luanil = { object = true } })
  for _, theme in ipairs(family.themes) do
    if theme.name == variants[name] then return theme end
  end
  error('no Stix theme for ' .. name)
end

-- Zed colors are #rrggbb or #rrggbbaa. Neovim has no alpha, so flatten onto
-- `base`; fully transparent becomes 'NONE'.
local function flatten(color, base)
  if #color == 7 then return color end
  local alpha = tonumber(color:sub(8, 9), 16) / 255
  if alpha == 0 then return 'NONE' end
  local out = '#'
  for i = 2, 6, 2 do
    local x, y = tonumber(color:sub(i, i + 1), 16), tonumber(base:sub(i, i + 1), 16)
    out = out .. string.format('%02x', math.floor(x * alpha + y * (1 - alpha) + 0.5))
  end
  return out
end

local function resolver(theme)
  local style = theme.style
  local base = style.background:sub(1, 7)
  local function ui(key) return flatten(assert(style[key], 'Stix has no color ' .. key), base) end
  return ui, base
end

--- Lualine theme using Stix's Vim mode colors.
function M.lualine(name)
  local ui = resolver(read_theme(name))
  local function mode(key)
    return {
      a = { fg = ui('vim.' .. key .. '.foreground'), bg = ui('vim.' .. key .. '.background'), gui = 'bold' },
      b = { fg = ui 'text', bg = ui 'element.background' },
      c = { fg = ui 'text.muted', bg = ui 'status_bar.background' },
    }
  end
  local muted = { fg = ui 'text.muted', bg = ui 'status_bar.background' }
  local normal = mode 'normal'
  return {
    normal = normal,
    insert = mode 'insert',
    visual = mode 'visual',
    replace = mode 'replace',
    command = normal,
    inactive = { a = muted, b = muted, c = muted },
  }
end

function M.load(name)
  local theme = read_theme(name)
  local syntax = theme.style.syntax
  local ui, base = resolver(theme)

  vim.cmd 'highlight clear'
  if vim.fn.exists 'syntax_on' == 1 then vim.cmd 'syntax reset' end
  vim.o.background = theme.appearance
  vim.o.termguicolors = true
  vim.g.colors_name = name

  local function hl(group, opts) vim.api.nvim_set_hl(0, group, opts) end

  -- Highlight each group with a Stix syntax token.
  local function token(key, groups)
    local s = assert(syntax[key], 'Stix has no syntax token ' .. key)
    local weight = s.font_weight
    local opts = {
      fg = flatten(s.color, base),
      italic = s.font_style == 'italic' or nil,
      bold = (weight == 'bold' or (type(weight) == 'number' and weight >= 600)) or nil,
    }
    for _, group in ipairs(groups) do
      hl(group, opts)
    end
  end

  local bg, float, line = ui 'editor.background', ui 'elevated_surface.background', ui 'editor.active_line.background'
  local text, muted, accent = ui 'text', ui 'text.muted', ui 'text.accent'
  local selected = ui 'element.selected'
  local variable = flatten(syntax.variable.color, base)

  -- Editor
  hl('Normal', { fg = variable, bg = bg })
  hl('NormalNC', { fg = variable, bg = bg })
  hl('NormalFloat', { fg = text, bg = float })
  hl('FloatBorder', { fg = ui 'border.focused', bg = float })
  hl('FloatTitle', { fg = accent, bg = float, bold = true })
  hl('Cursor', { fg = base, bg = accent })
  hl('lCursor', { link = 'Cursor' })
  hl('TermCursor', { link = 'Cursor' })
  hl('CursorLine', { bg = line })
  hl('CursorColumn', { bg = line })
  hl('ColorColumn', { bg = line })
  hl('LineNr', { fg = ui 'editor.line_number' })
  hl('CursorLineNr', { fg = ui 'editor.active_line_number', bold = true })
  hl('SignColumn', { bg = ui 'editor.gutter.background' })
  hl('FoldColumn', { fg = ui 'editor.line_number', bg = ui 'editor.gutter.background' })
  hl('Folded', { fg = muted, bg = line })
  hl('WinSeparator', { fg = ui 'border' })
  hl('VertSplit', { link = 'WinSeparator' })
  hl('NonText', { fg = ui 'border.disabled' })
  hl('Whitespace', { fg = ui 'border.disabled' })
  hl('SpecialKey', { fg = ui 'editor.invisible' })
  hl('EndOfBuffer', { fg = ui 'border.disabled' })
  hl('Visual', { bg = flatten(theme.style.players[1].selection, base) })
  hl('VisualNOS', { link = 'Visual' })
  hl('Search', { bg = ui 'search.match_background' })
  hl('IncSearch', { bg = ui 'search.active_match_background', bold = true })
  hl('CurSearch', { link = 'IncSearch' })
  hl('Substitute', { link = 'IncSearch' })
  hl('MatchParen', { fg = accent, bg = selected, bold = true })
  hl('Pmenu', { fg = text, bg = float })
  hl('PmenuSel', { fg = text, bg = selected, bold = true })
  hl('PmenuSbar', { bg = float })
  hl('PmenuThumb', { bg = ui 'scrollbar.thumb.hover_background' })
  hl('WildMenu', { link = 'PmenuSel' })
  hl('StatusLine', { fg = text, bg = ui 'status_bar.background' })
  hl('StatusLineNC', { fg = muted, bg = ui 'status_bar.background' })
  hl('TabLine', { fg = muted, bg = ui 'tab.inactive_background' })
  hl('TabLineFill', { bg = ui 'tab_bar.background' })
  hl('TabLineSel', { fg = text, bg = ui 'tab.active_background', bold = true })
  hl('WinBar', { fg = muted, bg = ui 'toolbar.background' })
  hl('WinBarNC', { fg = ui 'text.disabled', bg = ui 'toolbar.background' })
  hl('Directory', { fg = ui 'info' })
  hl('ErrorMsg', { fg = ui 'error' })
  hl('WarningMsg', { fg = ui 'warning' })
  hl('ModeMsg', { fg = accent, bold = true })
  hl('MoreMsg', { fg = ui 'success' })
  hl('Question', { fg = ui 'info' })
  hl('SpellBad', { sp = ui 'error', undercurl = true })
  hl('SpellCap', { sp = ui 'warning', undercurl = true })
  hl('SpellRare', { sp = ui 'info', undercurl = true })
  hl('SpellLocal', { sp = ui 'hint', undercurl = true })

  -- Syntax and treesitter
  token('variable', { 'Identifier', '@variable', '@variable.parameter' })
  token('variable.special', { '@variable.builtin' })
  token('property', { '@property', '@variable.member' })
  token('comment', { 'Comment', '@comment' })
  token('comment.doc', { 'SpecialComment', '@comment.documentation' })
  token('property.comment.error', { '@comment.error' })
  token('keyword.comment.warn', { '@comment.warning' })
  token('constant.comment.todo', { 'Todo', '@comment.todo', '@comment.note' })
  token('constant', { 'Constant', '@constant', '@constant.builtin' })
  token('string', { 'String', 'Character', '@string', '@character' })
  token('string.escape', { 'SpecialChar', '@string.escape' })
  token('string.regex', { '@string.regexp' })
  token('string.special', { '@string.special' })
  token('string.special.symbol', { '@string.special.symbol' })
  token('number', { 'Number', 'Float', '@number', '@number.float' })
  token('boolean', { 'Boolean', '@boolean' })
  token('function', { 'Function', '@function', '@function.builtin', '@function.call', '@function.method', '@function.method.call' })
  token('constructor', { '@constructor' })
  token('keyword', { 'Statement', 'Conditional', 'Repeat', 'Keyword', 'Exception', 'Include', 'StorageClass', '@keyword' })
  token('operator', { 'Operator', '@operator', '@keyword.operator' })
  token('label', { 'Label', '@label' })
  token('macro', { 'Macro', 'Define', '@function.macro' })
  token('preproc', { 'PreProc', 'PreCondit', '@keyword.directive' })
  token('type', { 'Type', 'Structure', 'Typedef', '@type', '@type.builtin' })
  token('namespace', { '@module' })
  token('attribute', { '@attribute', '@tag.attribute' })
  token('tag', { 'Tag', '@tag' })
  token('punctuation', { 'Delimiter', '@punctuation' })
  token('punctuation.bracket', { '@punctuation.bracket', '@tag.delimiter' })
  token('punctuation.delimiter', { '@punctuation.delimiter' })
  token('punctuation.special', { 'Special', '@punctuation.special' })
  token('punctuation.list_marker', { '@markup.list' })
  token('title', { 'Title', '@markup.heading' })
  token('text.literal', { '@markup.raw' })
  token('link_text', { '@markup.link.label' })
  token('link_uri', { 'Underlined', '@markup.link', '@markup.link.url' })
  hl('@markup.strong', { fg = flatten(syntax['emphasis.strong'].color, base), bold = true })
  hl('@markup.italic', { fg = flatten(syntax.emphasis.color, base), italic = true })
  hl('Debug', { fg = ui 'error' })
  hl('Error', { fg = ui 'error' })

  -- LSP semantic tokens
  token('macro', { '@lsp.type.macro' })
  token('enum', { '@lsp.type.enum' })
  token('variant', { '@lsp.type.enumMember' })
  token('namespace', { '@lsp.type.namespace' })
  token('mutable', { '@lsp.typemod.variable.mutable', '@lsp.typemod.parameter.mutable' })
  token('function.static', { '@lsp.typemod.function.static', '@lsp.typemod.method.static' })

  -- Diff and git
  local added, modified, deleted = ui 'version_control.added', ui 'version_control.modified', ui 'version_control.deleted'
  hl('DiffAdd', { bg = ui 'created.background' })
  hl('DiffChange', { bg = ui 'modified.background' })
  hl('DiffDelete', { fg = deleted, bg = ui 'deleted.background' })
  hl('DiffText', { bg = ui 'version_control.word_added' })
  for group, color in pairs { Added = added, Changed = modified, Removed = deleted } do
    hl(group, { fg = color })
  end
  for group, color in pairs { Add = added, Change = modified, Delete = deleted } do
    hl('GitSigns' .. group, { fg = color })
  end

  -- Diagnostics and LSP
  for group, key in pairs { Error = 'error', Warn = 'warning', Info = 'info', Hint = 'hint', Ok = 'success' } do
    hl('Diagnostic' .. group, { fg = ui(key) })
    hl('DiagnosticUnderline' .. group, { sp = ui(key), undercurl = true })
    hl('DiagnosticVirtualText' .. group, { fg = ui(key), bg = ui(key .. '.background') })
  end
  hl('LspReferenceText', { bg = ui 'editor.document_highlight.write_background' })
  hl('LspReferenceRead', { bg = ui 'editor.document_highlight.read_background' })
  hl('LspReferenceWrite', { bg = ui 'editor.document_highlight.write_background' })
  hl('LspInlayHint', { fg = ui 'text.placeholder', italic = true })
  token('predictive', { 'CopilotSuggestion' })

  -- Telescope and Neo-tree
  hl('TelescopeNormal', { fg = text, bg = float })
  hl('TelescopeBorder', { link = 'FloatBorder' })
  hl('TelescopeSelection', { fg = text, bg = selected })
  hl('TelescopeMatching', { fg = accent, bold = true })
  hl('NeoTreeNormal', { fg = text, bg = ui 'panel.background' })
  hl('NeoTreeNormalNC', { link = 'NeoTreeNormal' })
  hl('NeoTreeGitAdded', { fg = added })
  hl('NeoTreeGitModified', { fg = modified })
  hl('NeoTreeGitDeleted', { fg = deleted })

  -- Built-in terminal
  for i, color in ipairs { 'black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white' } do
    vim.g['terminal_color_' .. (i - 1)] = ui('terminal.ansi.' .. color)
    vim.g['terminal_color_' .. (i + 7)] = ui('terminal.ansi.bright_' .. color)
  end
end

return M
