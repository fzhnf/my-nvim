local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'vyfor/cord.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('cord').setup {
        display = { theme = 'minecraft', flavor = 'accent' },
        buttons = {
          {
            label = 'View Repository',
            url = function(opts) return opts.repo_url end,
          },
        },
      }
    end,
  },
  {
    vp.gh 'fzhnf/nvimesweeper',
    cmd = 'Nvimesweeper',
    after = function() require('nvimesweeper').setup {} end,
  },
}
