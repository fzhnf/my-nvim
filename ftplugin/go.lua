-- mise: go:golang.org/x/tools/gopls, go:golang.org/x/tools/cmd/goimports, gofumpt, go:github.com/fatih/gomodifytags, go:github.com/josharian/impl, golangci-lint
-- local: -
-- gopls is enabled in plugins/lsp.lua.

if not vim.g.loaded_lang_go then
  require('nvim-treesitter').install { 'go', 'gomod', 'gowork', 'gosum' }

  require('conform').formatters_by_ft.go = { 'goimports', 'gofumpt' }
  require('lint').linters_by_ft.go = { 'golangcilint' }
end
vim.g.loaded_lang_go = true
