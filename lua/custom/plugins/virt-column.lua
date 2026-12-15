return {
  'lukas-reineke/virt-column.nvim',
  lazy = false, -- Load the plugin immediately
  config = function()
    require('virt-column').setup {
      char = '│', -- Use a skinny line character
      virtcolumn = '100', -- Specify the column number(s) where you want the line
    }
  end,
}
