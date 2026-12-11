-- global bins: rust-analyzer (rustup)
-- project bins: -

if not vim.g.loaded_lang_rust then
  require('nvim-treesitter').install { 'rust' }

  -- Some languages (like rust) have entire language plugins that can be useful:
  --    https://github.com/mrcjkb/rustaceanvim
  --
  -- But for many setups, the LSP (`rust_analyzer`) will work just fine
  vim.lsp.enable 'rust_analyzer'
end
vim.g.loaded_lang_rust = true
