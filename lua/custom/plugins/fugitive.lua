return {
  'tpope/vim-fugitive',
  lazy = false, -- Load the plugin immediately
  config = function() vim.keymap.set('n', '<leader>gs', ':Git add . | Git commit<CR>', { noremap = true, silent = true, desc = 'Stage & commit all' }) end,
}
