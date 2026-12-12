local vp = require 'helper.vimpack'

return {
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
    end,
    keys = {
      { mode = 'n', '<leader>qs', function() require('persisted').load() end, desc = 'Restore Session' },
      { mode = 'n', '<leader>qS', function() require('persisted').select() end, desc = 'Select Session' },
      { mode = 'n', '<leader>ql', function() require('persisted').load { last = true } end, desc = 'Restore Last Session' },
      { mode = 'n', '<leader>qd', function() require('persisted').stop() end, desc = "Don't Save Current Session" },
    },
  },
}
