-- global bins: gopls, goimports, gofumpt, gomodifytags, impl, golangci-lint
-- project bins: -
-- NOTE: gopls is configured/enabled at startup in plugins/lsp.lua because it
-- serves go/gomod/gowork/gosum, not just `go`.

if not vim.g.loaded_lang_go then
  require('nvim-treesitter').install { 'go', 'gomod', 'gowork', 'gosum' }

  require('conform').formatters_by_ft.go = { 'goimports', 'gofumpt' }
  require('lint').linters_by_ft.go = { 'golangcilint' }
end
vim.g.loaded_lang_go = true
