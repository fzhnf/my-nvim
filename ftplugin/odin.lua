-- mise: ols, go:github.com/DanielGavin/ols/cmd/odinfmt
-- local: -

if not vim.g.loaded_lang_odin then
  require('nvim-treesitter').install { 'odin' }

  vim.lsp.enable 'ols'

  require('conform').formatters_by_ft.odin = { 'odinfmt' }
end
vim.g.loaded_lang_odin = true
