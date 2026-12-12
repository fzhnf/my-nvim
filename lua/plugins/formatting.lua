local vp = require 'helper.vimpack'

local function notify_conform_status()
  local buf = vim.b.autoformat
  local on = buf == nil and vim.g.autoformat or buf
  vim.notify('Auto format: ' .. (on and 'on' or 'off'))
end

return {
  {
    vp.gh 'stevearc/conform.nvim',
    lazy = false,
    before = function() vim.g.autoformat = true end,
    keys = {
      {
        '<leader>uf',
        function()
          vim.g.autoformat = not vim.g.autoformat
          notify_conform_status()
        end,
        desc = 'Toggle Auto [F]ormat (global)',
      },
      {
        '<leader>uF',
        function()
          local effective = vim.b.autoformat
          if effective == nil then effective = vim.g.autoformat end
          vim.b.autoformat = not effective
          notify_conform_status()
        end,
        desc = 'Toggle Auto [F]ormat (buffer)',
      },
    },
    after = function()
      require('conform').setup {
        notify_on_error = false,
        format_on_save = function(bufnr)
          -- buffer override beats the global switch (toggled with <leader>uf / <leader>uF)
          local on = vim.b[bufnr].autoformat
          if on == nil then on = vim.g.autoformat ~= false end
          if not on then return nil end

          -- Only format filetypes with a formatter registered by ftplugin/<ft>.lua.
          local ft = vim.bo[bufnr].filetype
          if not require('conform').formatters_by_ft[ft] then return nil end

          return { timeout_ms = ft == 'markdown' and 2000 or 500 }
        end,
        default_format_opts = {
          lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
        },
        -- You can also specify external formatters in here.
        formatters_by_ft = {
          -- rust = { 'rustfmt' },
          -- Conform can also run multiple formatters sequentially
          -- python = { "isort", "black" },
          --
          -- You can use 'stop_after_first' to run the first available formatter from the list
          -- javascript = { "prettierd", "prettier", stop_after_first = true },
        },
      }
      vim.keymap.set({ 'n', 'v' }, '<leader>cf', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })
    end,
  },
}
