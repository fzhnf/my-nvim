local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'ricardoramirezr/blade-nav.nvim',
    ft = 'blade',
    after = function()
      ---@diagnostic disable-next-line: missing-fields
      require('blade-nav').setup {
        close_tag_on_complete = false,
        integrations = { cmp = false },
        annotations = { create_keymaps = false },
      }
      -- vim.keymap.set('n', '<leader>bv', '<cmd>BladeNavToggleShowValues<cr>', { desc = 'BladeNav: toggle show annotations' })
      -- vim.keymap.set('n', '<leader>bcc', '<cmd>BladeNavClearCache<cr>', { desc = 'BladeNav: clear cache' })
    end,
    keys = {
      {
        '<leader>bv',
        '<cmd>BladeNavToggleShowValues<cr>',
        desc = 'BladeNav: toggle show annotations',
        mode = 'n',
      },
      {

        '<leader>bcc',
        '<cmd>BladeNavClearCache<cr>',
        desc = 'BladeNav: clear cache',
        mode = 'n',
      },
    },
  },
  {

    vp.gh 'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    -- after = function() vim.keymap.set('n', '<leader>cp', '<cmd>MarkdownPreview<cr>', { buf = 0, desc = 'Markdown Preview' }) end,
    keys = {
      { '<leader>cp', '<cmd>MarkdownPreview<cr>', ft = 'markdown', desc = 'Markdown Preview', mode = 'n' },
    },
  },
  {
    vp.gh 'MeanderingProgrammer/render-markdown.nvim',
    ft = 'markdown',
    after = function()
      require('render-markdown').setup {
        code = { sign = false, width = 'block', right_pad = 1 },
        heading = { sign = false, icons = {} },
        checkbox = { enabled = false },
      }
    end,
  },
  {

    vp.gh 'chomosuke/typst-preview.nvim',
    ft = 'typst',
    after = function()
      require('typst-preview').setup { dependencies_bin = { tinymist = 'tinymist' } }
      -- vim.keymap.set('n', '<leader>cp', '<cmd>TypstPreviewToggle<cr>', { buf = 0, desc = 'Toggle Typst Preview' })
      -- vim.keymap.set('n', '<leader>cP', '<cmd>LspTinymistPinMain<cr>', { buf = 0, desc = 'Tinymist: Pin main file' })
    end,
    keys = {
      { '<leader>cp', '<cmd>TypstPreviewToggle<cr>', ft = 'typst', desc = 'Toggle Typst Preview', mode = 'n' },
      { '<leader>cP', '<cmd>LspTinymistPinMain<cr>', ft = 'typst', desc = 'Tinymist: Pin main file', mode = 'n' },
    },
  },
}
