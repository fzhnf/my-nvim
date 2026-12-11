-- global bins: basedpyright, ruff
-- project bins: -

if not vim.g.loaded_lang_python then
  require('nvim-treesitter').install { 'python' }

  vim.lsp.config('ruff', {
    cmd_env = { RUFF_TRACE = 'messages' },
    init_options = { settings = { logLevel = 'error' } },
  })

  vim.lsp.config('basedpyright', {
    capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
  })

  vim.lsp.enable { 'ruff', 'basedpyright' }

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('lang-python-lsp', { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client and client.name == 'ruff' then client.server_capabilities.hoverProvider = false end
    end,
  })

  require('conform').formatters_by_ft.python = { 'ruff_organize_imports', 'ruff_format' }
  require('lint').linters_by_ft.python = { 'ruff' }
end
vim.g.loaded_lang_python = true
