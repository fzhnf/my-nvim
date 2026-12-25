-- mise: markdownlint-cli2, npm:markdown-toc
-- local: -

if not vim.g.loaded_lang_markdown then
  require('nvim-treesitter').install { 'markdown', 'markdown_inline' }

  local conform = require 'conform'
  conform.formatters['markdown-toc'] = {
    condition = function(_, ctx)
      for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
        if line:find '<!%-%- toc %-%->' then return true end
      end
      return false
    end,
  }
  conform.formatters['markdownlint-cli2'] = {
    args = { '--config', vim.fn.stdpath 'config' .. '/.markdownlint-cli2.yaml', '--fix', '$FILENAME' },
    condition = function(_, ctx)
      local diag = vim.tbl_filter(function(d) return d.source == 'markdownlint' end, vim.diagnostic.get(ctx.buf))
      return #diag > 0
    end,
  }
  conform.formatters_by_ft.markdown = { 'markdownlint-cli2', 'markdown-toc' }

  local lint = require 'lint'
  ---@diagnostic disable-next-line: param-type-mismatch
  lint.linters['markdownlint-cli2'] = vim.tbl_deep_extend('force', lint.linters['markdownlint-cli2'], {
    args = { '--config', vim.fn.stdpath 'config' .. '/.markdownlint-cli2.yaml', '-' },
  })
  lint.linters_by_ft.markdown = { 'markdownlint-cli2' }
end

vim.g.loaded_lang_markdown = true
