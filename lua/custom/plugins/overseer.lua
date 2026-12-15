-- Task runner. Built-in templates already cover cargo, make, just, npm, task,
-- mise, deno, tox and VS Code tasks.json; Go and Python are added below.
return {
  'stevearc/overseer.nvim',
  cmd = { 'OverseerRun', 'OverseerToggle', 'OverseerOpen', 'OverseerClose', 'OverseerShell', 'OverseerTaskAction' },
  keys = {
    { '<leader>or', '<cmd>OverseerRun<cr>', desc = 'Overseer Run' },
    { '<leader>ot', '<cmd>OverseerToggle<cr>', desc = 'Overseer Toggle' },
    { '<leader>oo', '<cmd>OverseerOpen<cr>', desc = 'Overseer Open' },
    { '<leader>os', '<cmd>OverseerShell<cr>', desc = 'Overseer Shell command' },
    -- v2 renamed OverseerQuickAction -> OverseerTaskAction
    { '<leader>oq', '<cmd>OverseerTaskAction<cr>', desc = 'Overseer Task Action' },
    {
      '<leader>ol',
      function()
        local overseer = require 'overseer'
        local tasks = overseer.list_tasks { sort = require('overseer.task_list').sort_finished_recently }
        if vim.tbl_isempty(tasks) then
          vim.notify('No tasks found', vim.log.levels.WARN)
        else
          overseer.run_action(tasks[1], 'restart')
        end
      end,
      desc = 'Overseer Restart last task',
    },
  },
  config = function()
    local overseer = require 'overseer'
    overseer.setup {
      task_list = {
        direction = 'bottom',
        min_height = 15,
        max_height = 20,
      },
    }

    -- Show output in the bottom dock as soon as a task starts
    local components = { 'default', { 'open_output', on_start = 'always', direction = 'dock', focus = false } }

    -- Go
    for _, t in ipairs {
      { name = 'go run .', args = { 'run', '.' } },
      { name = 'go run file', args = function() return { 'run', vim.fn.expand '%:p' } end },
      { name = 'go test ./...', args = { 'test', './...' } },
      { name = 'go build ./...', args = { 'build', './...' } },
      { name = 'go vet ./...', args = { 'vet', './...' } },
    } do
      overseer.register_template {
        name = t.name,
        condition = { filetype = { 'go', 'gomod' } },
        builder = function()
          local args = type(t.args) == 'function' and t.args() or t.args
          return { cmd = vim.list_extend({ 'go' }, args), components = components }
        end,
      }
    end

    -- Python: prefer the project's .venv interpreter when present
    local function python()
      local venv = vim.fs.find('.venv', { upward = true, type = 'directory', path = vim.fn.expand '%:p:h' })[1]
      if venv and vim.fn.executable(venv .. '/bin/python') == 1 then return venv .. '/bin/python' end
      return 'python3'
    end
    overseer.register_template {
      name = 'python run file',
      condition = { filetype = { 'python' } },
      builder = function() return { cmd = { python(), vim.fn.expand '%:p' }, components = components } end,
    }
    overseer.register_template {
      name = 'pytest',
      condition = { filetype = { 'python' } },
      builder = function() return { cmd = { python(), '-m', 'pytest' }, components = components } end,
    }
  end,
}
