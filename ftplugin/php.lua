-- mise: composer:laravel/laravel-lsp, composer:phpactor/phpactor (optional)
-- local: vendor/bin/pint, vendor/bin/phpstan, node_modules/.bin/prettier

if not vim.g.loaded_lang_php then
  require('nvim-treesitter').install { 'php', 'php_only', 'blade', 'phpdoc' }

  vim.lsp.config('laravel_lsp', {
    cmd = { 'laravel-lsp' },
    filetypes = { 'php', 'blade' },
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, 'artisan')
      if root then on_dir(root) end
    end,
    init_options = { phpEnvironment = 'local' },
  })
  vim.lsp.config('phpactor', { filetypes = { 'php', 'blade' } })
  vim.lsp.enable 'laravel_lsp'
  if vim.fn.executable 'phpactor' == 1 then vim.lsp.enable 'phpactor' end

  local conform = require 'conform'
  conform.formatters.pint_blade = { inherit = 'pint', prepend_args = { '--blade' } }

  local function pint_formatter(name)
    return function(bufnr)
      local root = vim.fs.root(bufnr, 'composer.json')
      return ((root and vim.uv.fs_stat(root .. '/vendor/bin/pint')) or vim.fn.executable 'pint' == 1) and { name } or {}
    end
  end

  conform.formatters_by_ft.php = pint_formatter 'pint'
  conform.formatters_by_ft.blade = pint_formatter 'pint_blade'

  local lint = require 'lint'
  lint.linters.phpstan = vim.tbl_deep_extend('force', lint.linters.phpstan, {
    cmd = function()
      local root = vim.fs.root(0, { 'vendor', 'composer.json' })
      local bin = root and (root .. '/vendor/bin/phpstan')
      return (bin and vim.uv.fs_stat(bin)) and bin or 'phpstan'
    end,
  })
  lint.linters_by_ft.php = { 'phpstan' }
end
vim.g.loaded_lang_php = true
