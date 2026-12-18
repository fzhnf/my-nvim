-- Blade uses the PHP language setup.
dofile(vim.fs.joinpath(vim.fn.stdpath 'config', 'ftplugin', 'php.lua'))

if not vim.g.loaded_lang_blade then
  require('nvim-treesitter').install 'blade'

  local conform = require 'conform'
  conform.formatters.pint_blade = { inherit = 'pint', prepend_args = { '--blade' } }
  conform.formatters_by_ft.blade = function(bufnr)
    local root = vim.fs.root(bufnr, 'composer.json')
    return ((root and vim.uv.fs_stat(root .. '/vendor/bin/pint')) or vim.fn.executable 'pint' == 1) and { 'pint_blade' } or {}
  end
end
vim.g.loaded_lang_blade = true
