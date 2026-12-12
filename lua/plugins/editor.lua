local vp = require 'helper.vimpack'

local specs = {
  {
    vp.gh 'NMAC427/guess-indent.nvim',
    after = function() require('guess-indent').setup {} end,
  },
  {
    -- Useful plugin to show you pending keybinds.
    vp.gh 'folke/which-key.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('which-key').setup {
        -- Delay between pressing a key and opening which-key (milliseconds)
        delay = 0,
        icons = { mappings = vim.g.have_nerd_font },
        -- Document existing key chains
        spec = {
          { '<leader>b', group = '[B]uffers', mode = { 'n', 'v' } },
          { '<leader>q', group = 'Session [Q]uery', mode = { 'n', 'v' } },
          { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
          { '<leader>f', group = '[F]ind', mode = { 'n', 'v' } },
          { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
          { '<leader>t', group = '[T]oggle' },
          { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
          { '<leader>u', group = '[U]I Toggles', mode = { 'n', 'v' } },
          { '<leader>x', group = 'Diagnostics / [Q]uickfix', mode = { 'n', 'v' } },
          { 'gr', group = 'LSP Actions', mode = { 'n' } },
        },
      }
    end,
  },
  {
    -- Highlight todo, notes, etc in comments
    vp.gh 'folke/todo-comments.nvim',
    after = function() require('todo-comments').setup { signs = false } end,
  },
  {
    vp.gh 'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function()
      local gitsigns = require 'gitsigns'
      gitsigns.setup {
        signs = {
          add = { text = '+' }, ---@diagnostic disable-line: missing-fields
          change = { text = '~' }, ---@diagnostic disable-line: missing-fields
          delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
          topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
          changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
        },
        -- gitsigns.nvim's recommended keymaps:
        on_attach = function(bufnr)
          -- Navigation
          vim.keymap.set('n', ']c', function()
            if vim.wo.diff then
              vim.cmd.normal { ']c', bang = true }
            else
              gitsigns.nav_hunk 'next'
            end
          end, { desc = 'Jump to next git [c]hange', buf = bufnr })

          vim.keymap.set('n', '[c', function()
            if vim.wo.diff then
              vim.cmd.normal { '[c', bang = true }
            else
              gitsigns.nav_hunk 'prev'
            end
          end, { desc = 'Jump to previous git [c]hange', buf = bufnr })

          -- Visual mode actions
          vim.keymap.set('v', '<leader>hs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [s]tage hunk', buf = bufnr })
          vim.keymap.set('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [r]eset hunk', buf = bufnr })
          -- Normal mode actions
          vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
          vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk', buf = bufnr })
          vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer', buf = bufnr })
          vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer', buf = bufnr })
          vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
          vim.keymap.set('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = 'git preview hunk [i]nline', buf = bufnr })
          vim.keymap.set('n', '<leader>hb', function() gitsigns.blame_line { full = true } end, { desc = 'git [b]lame line', buf = bufnr })
          vim.keymap.set('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index', buf = bufnr })
          vim.keymap.set('n', '<leader>hD', function() gitsigns.diffthis '~' end, { desc = 'git [D]iff against last commit', buf = bufnr })
          vim.keymap.set('n', '<leader>hQ', function() gitsigns.setqflist 'all' end, { desc = 'git hunk [Q]uickfix list (all files in repo)', buf = bufnr })
          vim.keymap.set('n', '<leader>hq', gitsigns.setqflist, { desc = 'git hunk [q]uickfix list (all changes in this file)', buf = bufnr })
          -- Toggles
          vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line', buf = bufnr })
          vim.keymap.set('n', '<leader>tw', gitsigns.toggle_word_diff, { desc = '[T]oggle git intra-line [w]ord diff', buf = bufnr })
          -- Text object
          vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { desc = 'text object [i]nside [h]unk', buf = bufnr })
        end,
      }
    end,
  },

  -- [[ Buffers ]]
  {
    vp.gh 'nvim-mini/mini.bufremove',
    after = function() require('mini.bufremove').setup() end,
    keys = {
      {
        '<leader>bd',
        function() require('mini.bufremove').delete(0) end,
        desc = 'Delete [B]uffer',
      },
      {
        '<leader>bo',
        function()
          local cur = vim.api.nvim_get_current_buf()
          for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if buf ~= cur and vim.bo[buf].buflisted then require('mini.bufremove').delete(buf) end
          end
        end,
        desc = 'Delete Other [B]uffers',
      },
      {
        '<leader>bD',
        function()
          local cur = vim.api.nvim_get_current_buf()
          local others = vim.tbl_filter(function(buf) return buf ~= cur and vim.bo[buf].buflisted end, vim.api.nvim_list_bufs())
          for _, buf in ipairs(others) do
            require('mini.bufremove').delete(buf)
          end
          require('mini.bufremove').delete(cur)
        end,
        desc = 'Delete All Listed [B]uffers',
      },
    },
  },

  -- [[ Find & Replace ]]
  {
    vp.gh 'MagicDuck/grug-far.nvim',
    after = function() require('grug-far').setup { headerMaxWidth = 80 } end,
    keys = {
      {
        '<leader>sr',
        function()
          local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
          require('grug-far').open {
            transient = true,
            prefills = { filesFilter = ext and ext ~= '' and '*.' .. ext or nil },
          }
        end,
        desc = '[S]earch and [R]eplace (grug-far)',
      },
    },
  },

  -- [[ Fuzzy Finder (files, lsp, etc) ]]
  {

    vp.gh 'dmtrKovalenko/fff',
    before = function()
      vim.g.fff = {
        lazy_sync = true,
        debug = { enabled = false, show_scores = false },
      }
    end,
    keys = {
      { '<leader><space>', function() require('fff').find_files() end, desc = 'FFFind files', mode = 'n' },
      { '<leader>ff', function() require('fff').find_files() end, desc = '[S]ind [F]iles (fff)', mode = 'n' },
      { '<leader>sg', function() require('fff').live_grep() end, desc = '[S]earch by [G]rep (fff)', mode = 'n' },
      {
        '<leader>sw',
        function() require('fff').live_grep_under_cursor() end,
        desc = '[S]earch current [W]ord (fff)',
        mode = { 'n', 'v' },
      },
      { '<leader>sR', function() require('fff').resume() end, desc = '[S]earch [R]esume (fff)', mode = 'n' },
      { '<leader>sz', function() require('fff').live_grep { grep = { modes = { 'fuzzy', 'plain' } } } end, desc = '[S]earch f[u]zzy (fff)', mode = 'n' },
    },
  },
  {
    vp.gh 'FylerOrg/fyler.nvim',
    after = function()
      require('fyler').setup {
        integrations = { icon = 'mini_icons' },
        use_as_default_explorer = true,
        kind = 'split_right_most',
        kind_presets = { split_right_most = { width = '20%' } },
        win_opts = { winhighlight = 'Normal:NormalFloat', fillchars = 'eob: ' },
        extensions = {
          trash = { enabled = true },
          git = { enabled = true },
        },
        mappings = {
          n = {
            ['<leader>E'] = { action = 'close', desc = 'Close fyler' },
            ['s'] = { action = 'select', args = { vsplit = true }, desc = 'Open in vertical split' },
            ['S'] = { action = 'select', args = { split = true }, desc = 'Open in horizontal split' },
            ['-'] = { action = 'visit', args = { parent = true }, desc = 'Go to parent directory' },
            -- Copy Path (Y)
            ['Y'] = {
              action = function(self)
                local node = require('fyler.finder').parse_cursor_line(self)
                if node and node.path then
                  vim.fn.setreg('+', node.path)
                  vim.notify('Copied: ' .. node.path)
                end
              end,
              desc = 'Copy path to clipboard',
            },
            -- Open with System App (O), default xdg-open
            ['O'] = {
              action = function(self)
                local node = require('fyler.finder').parse_cursor_line(self)
                if node and node.path then
                  if vim.ui.open then
                    vim.ui.open(node.path)
                  else
                    vim.cmd('!xdg-open ' .. vim.fn.shellescape(node.path))
                  end
                end
              end,
              desc = 'Open with system app',
            },
            ['<C-S>'] = { disabled = true },
            ['<C-V>'] = { disabled = true },
            ['q'] = { disabled = true },
          },
        },
      }
    end,
    keys = {
      {
        '<leader>e',
        function()
          local finder = require 'fyler.finder'
          local inst = finder.instance_get_or_nil()
          if not inst then
            require('fyler').open { root_path = vim.uv.cwd() }
          elseif inst.win_id == vim.api.nvim_get_current_win() then
            require('fyler').close()
          else
            vim.api.nvim_set_current_win(inst.win_id)
          end
        end,
        desc = 'Explorer Fyler',
        mode = 'n',
      },
    },
  },
  {
    vp.cb 'andyg/leap.nvim',
    after = function()
      -- LEAP.NVIM
      require('leap').opts.preview = false
      require('leap.user').set_backdrop_highlight 'Comment'
    end,
    keys = {
      { mode = { 'n', 'x', 'o' }, '<S-CR>', '<Plug>(leap)' },
      -- Visit (jump - operate - jump back)
      { mode = { 'n', 'x', 'o' }, '<C-S-CR>', '<Plug>(leap-visit)' },
      {
        mode = { 'x', 'o' },
        'aN',
        function() require('leap.treesitter').select { opts = require('leap.user').with_traversal_keys('n', 'N') } end,
      },
      {
        mode = { 'x', 'o' },
        'iN',
        function() require('leap.treesitter').select { opts = require('leap.user').with_traversal_keys('n', 'N') } end,
      },
    },
  },
}

return specs
