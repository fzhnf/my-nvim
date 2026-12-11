-- global bins: lua-language-server, stylua
-- project bins: -
-- NOTE: lua_ls is configured/enabled at startup in plugins/lsp.lua.

if not vim.g.loaded_lang_lua then
  require('nvim-treesitter').install { 'lua' }

  require('conform').formatters_by_ft.lua = { 'stylua' }
end
vim.g.loaded_lang_lua = true
