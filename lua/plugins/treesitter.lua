local vp = require 'helper.vimpack'
-- [[ Configure Treesitter ]]
--  Used to highlight, edit, and navigate code
--
--  See `:help nvim-treesitter-intro`
return {
  {
    -- NOTE: You can also specify a branch or a specific commit
    vp.gh('nvim-treesitter/nvim-treesitter', { version = 'main' }),
    lazy = false,
    keys = {
      {
        '<leader>uT',
        function()
          local buf = vim.api.nvim_get_current_buf()
          if vim.treesitter.highlighter.active[buf] then
            vim.treesitter.stop(buf)
          else
            vim.treesitter.start(buf)
          end
        end,
        desc = 'Toggle [T]reesitter highlight',
      },
      { '<leader>uI', '<cmd>InspectTree<CR>', desc = 'Inspect [I] tree' },
    },
    after = function()
      -- Ensure basic parsers are installed
      local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
      require('nvim-treesitter').install(parsers)

      ---@param buf integer
      ---@param language string
      local function treesitter_try_attach(buf, language)
        -- Check if the buffer is valid (might not be after install completes)
        if not vim.api.nvim_buf_is_valid(buf) then return end

        -- Check if a parser exists and load it
        if not vim.treesitter.language.add(language) then return end

        -- Enable syntax highlighting and other treesitter features
        vim.treesitter.start(buf, language)

        -- Enable treesitter based folds
        -- For more info on folds see `:help folds`
        -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        -- vim.wo.foldmethod = 'expr'

        -- Check if treesitter indentation is available for this language, and if so enable it
        -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
        local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

        -- Enable treesitter based indentation
        if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
      end

      local available_parsers = require('nvim-treesitter').get_available()
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local buf, filetype = args.buf, args.match

          local language = vim.treesitter.language.get_lang(filetype)
          if not language then return end

          local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

          if vim.tbl_contains(installed_parsers, language) then
            -- Enable the parser if it is already installed
            treesitter_try_attach(buf, language)
          elseif vim.tbl_contains(available_parsers, language) then
            -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
            require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
          else
            -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
            treesitter_try_attach(buf, language)
          end
        end,
      })
    end,
  },
  {
    vp.gh('nvim-treesitter/nvim-treesitter-textobjects', { version = 'main' }),
    event = 'BufReadPost',
    after = function()
      local opts = {
        move = {
          enable = true,
          set_jumps = true, -- whether to set jumps in the jumplist
          keys = {
            -- Copy from LazyVim but replace C to O because C is now used by builtin multicursor
            goto_next_start = { [']f'] = '@function.outer', [']o'] = '@class.outer', [']a'] = '@parameter.inner' },
            goto_next_end = { [']F'] = '@function.outer', [']O'] = '@class.outer', [']A'] = '@parameter.inner' },
            goto_previous_start = { ['[f'] = '@function.outer', ['[o'] = '@class.outer', ['[a'] = '@parameter.inner' },
            goto_previous_end = { ['[F'] = '@function.outer', ['[O'] = '@class.outer', ['[A'] = '@parameter.inner' },
          },
        },
      }

      local TS = require 'nvim-treesitter-textobjects'
      if not TS.setup then
        vim.notify('nvim-treesitter-textobjects is outdated, run `:Pack update`', vim.log.levels.ERROR)
        return
      end
      TS.setup(opts)

      ---@param ft string
      local function have_textobjects(ft)
        local lang = vim.treesitter.language.get_lang(ft) or ft
        if not lang or not vim.treesitter.language.add(lang, { error = false }) then return false end
        return vim.treesitter.query.get(lang, 'textobjects') ~= nil
      end

      ---@param buf integer
      local function attach(buf)
        local ft = vim.bo[buf].filetype
        if not (vim.tbl_get(opts, 'move', 'enable') and have_textobjects(ft)) then return end
        ---@type table<string, table<string, string>>
        local moves = vim.tbl_get(opts, 'move', 'keys') or {}

        for method, keymaps in pairs(moves) do
          for key, query in pairs(keymaps) do
            local queries = type(query) == 'table' and query or { query }
            local parts = {}
            for _, q in ipairs(queries) do
              local part = q:gsub('@', ''):gsub('%..*', '')
              part = part:sub(1, 1):upper() .. part:sub(2)
              table.insert(parts, part)
            end
            local desc = table.concat(parts, ' or ')
            desc = (key:sub(1, 1) == '[' and 'Prev ' or 'Next ') .. desc
            desc = desc .. (key:sub(2, 2) == key:sub(2, 2):upper() and ' End' or ' Start')
            vim.keymap.set({ 'n', 'x', 'o' }, key, function()
              if vim.wo.diff and key:find '[cC]' then return vim.cmd('normal! ' .. key) end
              require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
            end, {
              buffer = buf,
              desc = desc,
              silent = true,
            })
          end
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('lazyvim_treesitter_textobjects', { clear = true }),
        callback = function(ev) attach(ev.buf) end,
      })
      vim.tbl_map(attach, vim.api.nvim_list_bufs())
    end,
  },
  {
    -- Sticky context header.
    vp.gh 'nvim-treesitter/nvim-treesitter-context',
    event = 'BufReadPost',
    cmd = 'TSContext',
    keys = {
      {
        '[h',
        function() require('treesitter-context').go_to_context(vim.v.count1) end,
        desc = 'Jump to enclosing [h]eader',
      },
      { '<leader>uc', '<cmd>TSContext toggle<CR>', desc = 'Toggle [C]ontext (sticky header)' },
    },
  },
}
