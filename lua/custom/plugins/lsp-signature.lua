return {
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
}
