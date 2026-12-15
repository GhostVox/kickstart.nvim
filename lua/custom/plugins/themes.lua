return {
  {
    'GhostVox/subliminal.nvim',
    lazy = false,
    priority = 1000,
  },
  -- An popular theme from GitHub
  {
    'folke/tokyonight.nvim',
    lazy = false,
    priority = 1000,
    opts = {},
  },

  -- Another popular theme
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = false,
    priority = 1000,
  },
  {
    'rose-pine/neovim',
    name = 'rose-pine',
    lazy = false,
    priority = 1000,
    config = function()
      require('rose-pine').setup {}
      -- Restores the saved theme. Nothing else should pick the startup theme.
      require 'custom.colorscheme-persist'
    end,
  },
  { 'lunacookies/vim-colors-xcode', lazy = false, priority = 1000 },
  { 'EdenEast/nightfox.nvim', lazy = false, priority = 1000 },
  {
    'projekt0n/github-nvim-theme',
    lazy = false,
    priority = 1000,
  },
  { 'ellisonleao/gruvbox.nvim', lazy = false, priority = 1000 },
}
