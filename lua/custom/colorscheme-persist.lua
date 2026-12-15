-- Restores the last chosen colorscheme on startup and saves it on every change.
-- This should be the only place that picks the startup theme.
local colorscheme_file = vim.fn.stdpath 'data' .. '/last_colorscheme'

local function read_saved()
  local f = io.open(colorscheme_file, 'r')
  if not f then return nil end
  local saved = f:read '*l'
  f:close()
  if saved and saved ~= '' then return saved end
end

-- Try the saved theme, then Matugen (if it has generated a palette), then habamax.
local candidates = { read_saved(), 'matugen', 'habamax' }
for i = 1, 3 do
  local name = candidates[i]
  if name and pcall(vim.cmd.colorscheme, name) then break end
end

-- Save colorscheme whenever it changes. Registered after the startup load so
-- a fallback theme never overwrites the saved choice.
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('colorscheme-persist', { clear = true }),
  callback = function()
    local name = vim.g.colors_name
    if not name or name == '' then return end
    local f = io.open(colorscheme_file, 'w')
    if f then
      f:write(name)
      f:close()
    end
  end,
})
