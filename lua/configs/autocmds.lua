-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when putting text
--  See `:help vim.hl.hl_op()`
vim.api.nvim_create_autocmd('TextPutPost', {
  callback = function()
    pcall(vim.hl.hl_op, {
      higroup = 'DiffAdd',
      timeout = 150,
    })
  end,
})
