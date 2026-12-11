-- global bins: tinymist
-- project bins: -

if not vim.g.loaded_lang_typst then
  require('nvim-treesitter').install { 'typst' }

  vim.lsp.config('tinymist', { settings = { formatterMode = 'typstyle' } })
  vim.lsp.enable 'tinymist'
end
vim.g.loaded_lang_typst = true
