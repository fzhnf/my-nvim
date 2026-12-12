-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('tima-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op { higroup = 'Visual', timeout = 300 } end,
})

vim.api.nvim_create_autocmd('TextPutPost', {
  desc = 'Highlight when put (pasting) text',
  group = vim.api.nvim_create_augroup('tima-highlight-put', { clear = true }),
  callback = function() vim.hl.hl_op { higroup = 'Visual', timeout = 300 } end,
})
