return {
  'mbbill/undotree',
  lazy = false, -- Load the plugin immediately
  config = function() vim.keymap.set('n', '<leader>u', ':UndotreeToggle<CR>', { noremap = true, silent = true }) end,
}
