local vp = require 'helper.vimpack'

return {
  {
    -- ============================================================
    -- PICKER
    -- mini.pick
    -- ============================================================
    vp.gh 'nvim-mini/mini.pick',
    after = function()
      -- `setup()` also sets `vim.ui.select`, so code actions / LSP symbols / any other
      -- select prompt goes through mini.pick instead of the bare `inputlist` default.
      require('mini.pick').setup {
        window = {
          config = function()
            local height, width = math.floor(0.618 * vim.o.lines), math.floor(0.618 * vim.o.columns)
            return {
              anchor = 'NW',
              height = height,
              width = width,
              row = math.floor(0.5 * (vim.o.lines - height)),
              col = math.floor(0.5 * (vim.o.columns - width)),
            }
          end,
        },
      }
    end,
  },
  {
    -- ============================================================
    -- SESSION MANAGEMENT
    -- persistence.nvim
    -- ============================================================
    vp.gh 'olimorris/persisted.nvim',
    after = function()
      require('persisted').setup {
        before_save = function()
          if package.loaded['fyler'] then require('fyler').close() end
        end,
      }

      vim.keymap.set('n', '<leader>qs', function() require('persisted').load() end, { desc = 'Restore Session' })
      vim.keymap.set('n', '<leader>qS', function() require('persisted').select() end, { desc = 'Select Session' })
      vim.keymap.set('n', '<leader>ql', function() require('persisted').load { last = true } end, { desc = 'Restore Last Session' })
      vim.keymap.set('n', '<leader>qd', function() require('persisted').stop() end, { desc = "Don't Save Current Session" })
    end,
  },
}
