local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'mfussenegger/nvim-lint',
    lazy = false,
    after = function()
      local lint = require 'lint'

      -- Skip linters whose binary is not installed; nvim-lint reports ENOENT otherwise.
      local function has_command(name)
        local linter = lint.linters[name]
        if not linter then return false end
        local ok, cmd = pcall(function() return type(linter.cmd) == 'function' and linter.cmd() or linter.cmd end)
        return ok and type(cmd) == 'string' and vim.fn.executable(cmd) == 1
      end

      -- Filetype-specific `linters_by_ft` (and linter overrides) live in ftplugin/<ft>.lua.
      local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = function()
          -- Only run the linter in buffers that you can modify in order to
          -- avoid superfluous noise, notably within the handy LSP pop-ups that
          -- describe the hovered symbol using Markdown.
          if vim.bo.modifiable then
            local names = vim.tbl_filter(has_command, lint.linters_by_ft[vim.bo.filetype] or {})
            if #names > 0 then lint.try_lint(names) end
          end
        end,
      })
    end,
  },
}
