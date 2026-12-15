-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
-- See the kickstart.nvim README for more information

---@module 'lazy'
---@type LazySpec
return{
  {
    'tpope/vim-fugitive',
    lazy = false, -- Load the plugin immediately
    config = function()
      -- Example keybinding for :Gstatus
      vim.keymap.set('n', '<leader>gs', ':Git add . | Git commit<CR>', { noremap = true, silent = true, desc = 'Stage & commit all' })
    end,
  },
  {
    'mbbill/undotree',
    lazy = false, -- Load the plugin immediately
    config = function()
      -- Optional: Set up a keybinding to toggle UndoTree
      vim.keymap.set('n', '<leader>u', ':UndotreeToggle<CR>', { noremap = true, silent = true })
    end,
  },
  {
    'ray-x/lsp_signature.nvim',
    lazy = false, -- Load the plugin immediately for signature help
    config = function()
      require('lsp_signature').setup {
        bind = true,
        hint_enable = false, -- no inline "🐼 param: ..." virtual text
        floating_window = true,
        transparency = nil, -- opaque: transparency let the code underneath bleed through
        handler_opts = { border = 'rounded' },
        max_width = 80,
        max_height = 8,
        doc_lines = 4, -- only a few docstring lines; use K for full docs
      }
    end,
  },
  {
    'lukas-reineke/virt-column.nvim',
    lazy = false, -- Load the plugin immediately
    config = function()
      require('virt-column').setup {
        char = '│', -- Use a skinny line character
        virtcolumn = '100', -- Specify the column number(s) where you want the line
      }
    end,
  },
}
