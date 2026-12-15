-- Settings for the VSCode Neovim extension. Loaded instead of everything else in this config.

-- Leader key
vim.g.mapleader = ' '
-- Enable search highlighting
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.clipboard = 'unnamedplus'
local vscode = require 'vscode'

-- Helper function for keybindings
local function map(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { silent = true }) end
-- Bind <Esc> to clear highlights AND close sidebars/panels
map('n', '<Esc>', function()
  vim.cmd 'noh' -- Clear search highlights
  vscode.action 'workbench.action.closeSidebar' -- Close the side bar (left/right)
  vscode.action 'workbench.action.closePanel' -- Close the bottom panel (terminal/output)
end)
-- ===== FILE EXPLORER =====
map('n', '-', function() vscode.action 'workbench.view.explorer' end)
-- Toggle the sidebar (Open/Close)
map('n', '<leader>e', function() vscode.action 'workbench.action.toggleSidebarVisibility' end)

-- If you want to specifically FOCUS the explorer or open it if closed
map('n', '<leader>E', function() vscode.action 'workbench.view.explorer' end)
map('n', '<leader>pv', function() vscode.action 'workbench.view.explorer' end)
map('n', '<leader>\\', function() vscode.action 'revealInExplorer' end)

-- ===== LSP / NAVIGATION =====
map('n', '<leader>ca', function() vscode.action 'editor.action.quickFix' end)
map('n', '<leader>rn', function() vscode.action 'editor.action.rename' end)
map('n', '<leader>ws', function() vscode.action 'workbench.action.showAllSymbols' end)
map('n', '<leader>ds', function() vscode.action 'workbench.action.gotoSymbol' end)
map('n', '<leader><C-k>', function() vscode.action 'editor.action.showHover' end)
map('n', '<leader>D', function() vscode.action 'editor.action.goToTypeDefinition' end)
map('n', 'gD', function() vscode.action 'editor.action.revealDeclaration' end)
map('n', 'gi', function() vscode.action 'editor.action.goToImplementation' end)
map('n', 'gr', function() vscode.action 'references-view.findReferences' end)
map('n', 'gd', function() vscode.action 'editor.action.revealDefinition' end)

-- ===== SEARCH =====
map('n', '<leader>sf', function() vscode.action 'workbench.action.quickOpen' end)
map('n', '<leader>sk', function() vscode.action 'workbench.action.openGlobalKeybindings' end)
map('n', '<leader>ss', function() vscode.action 'workbench.action.quickOpen' end)
map('n', '<leader>sw', function() vscode.action('workbench.action.findInFiles', { args = { query = vim.fn.expand '<cword>' } }) end)
map('n', '<leader>sg', function() vscode.action 'workbench.action.findInFiles' end)
map('n', '<leader>sd', function() vscode.action 'workbench.actions.view.problems' end)
map('n', '<leader><leader>', function() vscode.action 'workbench.action.quickOpen' end)
map('n', '<leader>/', function() vscode.action 'actions.find' end)

-- ===== FORMATTING & EDITING =====
map({ 'n', 'v' }, '<leader>f', function() vscode.action 'editor.action.formatDocument' end)
map('n', '<leader>d', function() vscode.action 'editor.action.copyLinesDownAction' end)
map('n', '<leader>x', function() vscode.action 'workbench.action.closeActiveEditor' end)

-- ===== GIT / DEBUG / AI =====
map('n', '<leader>gs', function() vscode.action 'workbench.view.scm' end)
map('n', '<leader>b', function() vscode.action 'editor.debug.action.toggleBreakpoint' end)
-- Open Copilot Chat (The sidebar view)
map('n', '<leader>cc', function() vscode.action 'workbench.action.chat.open' end)
-- Open Copilot Chat (The sidebar view)
map('n', '<leader>ci', function() vscode.action 'vscode.editorChat.start' end)
-- Accept suggestion (IntelliSense/Copilot) with Ctrl + y
vim.keymap.set('i', '<C-y>', function() require('vscode').action 'editor.action.acceptSelectedSuggestion' end)
-- ===== UTILS =====
map('n', '<Esc>', '<Cmd>noh<CR><Esc>')
-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('highlight_yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank {
      higroup = 'IncSearch', -- Use IncSearch for that orange look
      timeout = 200, -- Flash duration in milliseconds
    }
  end,
})
