-- Auto-save the buffer when leaving insert mode.
--
-- Auto-saves skip format-on-save (see `vim.b.autosaving` in the conform config)
-- so text doesn't jump around every time you hit <Esc>. A manual `:w` still formats.

local function can_save(buf)
  local bo = vim.bo[buf]
  return bo.modified
    and bo.buftype == ''
    and bo.modifiable
    and not bo.readonly
    and vim.api.nvim_buf_get_name(buf) ~= ''
end

vim.api.nvim_create_autocmd('InsertLeave', {
  group = vim.api.nvim_create_augroup('custom-autosave', { clear = true }),
  desc = 'Auto-save when returning to normal mode',
  callback = function(args)
    local buf = args.buf
    if not can_save(buf) then
      return
    end
    vim.b[buf].autosaving = true
    vim.api.nvim_buf_call(buf, function()
      vim.cmd 'silent! lockmarks update'
    end)
    vim.b[buf].autosaving = false
  end,
})
