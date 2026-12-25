-- mise:
-- local:

dofile(vim.fs.joinpath(vim.fn.stdpath 'config', 'ftplugin', 'sql.lua'))

if not vim.g.loaded_lang_plsql then
  require('conform').formatters_by_ft.plsql = { 'sqlfluff' }
  require('lint').linters_by_ft.plsql = { 'sqlfluff' }
end
vim.g.loaded_lang_plsql = true
