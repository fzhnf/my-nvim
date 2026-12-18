-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.hl_op()`
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    pcall(vim.hl.hl_op, {
      higroup = 'IncSearch',
      timeout = 300,
    })
  end,
})
vim.api.nvim_create_autocmd('TextPutPost', {
  callback = function()
    pcall(vim.hl.hl_op, {
      higroup = 'DiffAdd',
      timeout = 300,
    })
  end,
})
