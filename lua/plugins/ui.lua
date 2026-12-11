local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'nvim-mini/mini.icons',
    after = function()
      require('mini.icons').setup()
      MiniIcons.mock_nvim_web_devicons()
    end,
  },
  {
    vp.gh 'nvim-mini/mini.statusline',
    after = function()
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function() return '%2l:%-2v' end
    end,
  },
  {
    vp.gh 'j-hui/fidget.nvim',
    after = function() require('fidget').setup {} end,
  },
}
