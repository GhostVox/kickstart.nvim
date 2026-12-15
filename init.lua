if vim.g.vscode then
  require 'custom.vscode'
else
  require 'custom.options' -- sets the leader keys, so it must come before lazy
  require 'custom.keymaps'
  require 'custom.autocmds'
  require 'custom.lazy'
  require 'custom.autosave'
end

-- vim: ts=2 sts=2 sw=2 et
