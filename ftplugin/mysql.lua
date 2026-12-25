-- mise:
-- local:

dofile(vim.fs.joinpath(vim.fn.stdpath 'config', 'ftplugin', 'sql.lua'))

if not vim.g.loaded_lang_mysql then
  require('conform').formatters_by_ft.mysql = { 'sqlfluff' }
  require('lint').linters_by_ft.mysql = { 'sqlfluff' }
end
vim.g.loaded_lang_mysql = true
