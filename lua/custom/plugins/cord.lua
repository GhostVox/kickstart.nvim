return {
  'vyfor/cord.nvim',
  config = function()
    require('cord').setup {
      editor = {
        tooltip = 'The Superior Text Editor',
      },
      idle = {
        enabled = true,
        timeout = 300000,
      },
      timestamp = {
        enabled = true,
      },
      display = {
        show_repository = true,
      },
    }
  end,
}
