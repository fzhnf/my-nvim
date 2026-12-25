-- mise: conda:sqlfluff
-- local: -

-- Fallback dialect for buffers outside a configured project (.sqlfluff, pyproject.toml, ...)
local dialects = { sql = 'ansi', mysql = 'mysql', plsql = 'oracle' }
local config_files = { '.sqlfluff', 'pep8.ini', 'pyproject.toml', 'setup.cfg', 'tox.ini' }

local function has_project_config(dir) return vim.fs.find(config_files, { upward = true, path = dir })[1] ~= nil end

if not vim.g.loaded_lang_sql then
  require('nvim-treesitter').install { 'sql' }

  local conform = require 'conform'
  conform.formatters_by_ft.sql = { 'sqlfluff' }
  conform.formatters.sqlfluff = {
    require_cwd = false,
    args = function(_, ctx)
      local args = { 'format' }
      if not has_project_config(ctx.dirname) then table.insert(args, '--dialect=' .. (dialects[vim.bo[ctx.buf].filetype] or 'ansi')) end
      table.insert(args, '-')
      return args
    end,
  }

  local lint = require 'lint'
  lint.linters_by_ft.sql = { 'sqlfluff' }
  lint.linters.sqlfluff.args = {
    'lint',
    '--format=json',
    function()
      -- point sqlfluff at the project config found from the buffer
      local buf = vim.api.nvim_get_current_buf()
      local name = vim.api.nvim_buf_get_name(buf)
      local cfg = vim.fs.find(config_files, { upward = true, path = name ~= '' and vim.fs.dirname(name) or nil })[1]
      if cfg then return '--config=' .. cfg end
      return '--dialect=' .. (dialects[vim.bo[buf].filetype] or 'ansi')
    end,
    '-',
  }
end
vim.g.loaded_lang_sql = true
