return { -- Highlight, edit, and navigate code
  -- Uses the `main` branch (the old `master` branch is frozen and broken on Neovim 0.12).
  -- `main` only installs parsers/queries; highlighting, folds and indent are enabled below.
  -- Requires the `tree-sitter` CLI and a C compiler. See `:help nvim-treesitter`.
  'nvim-treesitter/nvim-treesitter',
  -- The `main` branch is a rewrite: there is no `nvim-treesitter.configs`
  -- module and no highlight/indent/fold options. The plugin only installs
  -- parsers and queries (which needs `tree-sitter`: `brew install
  -- tree-sitter-cli` on macOS, `pacman -S tree-sitter-cli` on Arch);
  -- Neovim itself does the highlighting and folding, switched on per
  -- buffer below. See `:help nvim-treesitter`.
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'
    ts.install { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'sql', 'query', 'vim', 'vimdoc' }

    -- Ruby's indent rules rely on Vim's regex syntax, so keep that on and
    -- leave its indenting to Vim.
    local regex_syntax_too = { ruby = true }
    local no_ts_indent = { ruby = true }

    vim.opt.foldenable = true
    vim.opt.foldlevelstart = 99 -- Start with all folds open
    vim.opt.foldnestmax = 3 -- Limit nested folds

    local function attach(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then return end
      if regex_syntax_too[lang] then vim.bo[buf].syntax = 'on' end
      if not no_ts_indent[lang] then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.wo[win][0].foldmethod = 'expr'
        vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then return end
        if vim.treesitter.language.add(lang) then
          attach(args.buf, lang)
        elseif vim.tbl_contains(ts.get_available(), lang) then
          -- Autoinstall a language the first time a file of it is opened.
          ts.install(lang):await(function(err)
            if not err then vim.schedule(function() attach(args.buf, lang) end) end
          end)
        end
      end,
    })
  end,

  -- Other treesitter plugins worth a look (use their `main` branches too):
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
