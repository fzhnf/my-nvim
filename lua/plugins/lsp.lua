local vp = require 'helper.vimpack'

-- [[ LSP Configuration ]]
-- Brief aside: **What is LSP?**
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a
-- particular language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.).
-- These Language Servers are standalone processes that communicate with some
-- "client" - in this case, Neovim.
--
-- If you're wondering about lsp vs treesitter, see `:help lsp-vs-treesitter`.

return {
  {
    vp.gh 'neovim/nvim-lspconfig',
    priority = 100,
    after = function()
      -- Neovim (>= 0.11) already provides the default LSP mappings on attach:
      --   global:        gra, gri, grn, grr, grt, grx, gO
      --   buffer-local:  K, insert <C-S>
      -- plus 'omnifunc', 'tagfunc', 'formatexpr' and document colors.
      -- See `:help lsp-defaults`.
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('tima-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = buf, desc = 'LSP: ' .. desc })
          end

          -- Not part of lsp-defaults: declaration (for example, a C header).
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)

          -- Highlight references under the cursor (not a default).
          if client and client:supports_method('textDocument/documentHighlight', buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('tima-lsp-highlight', { clear = false })

            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('tima-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'tima-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          -- Not a default either: a toggle for inlay hints (they displace code).
          if client and client:supports_method('textDocument/inlayHint', buf) then
            map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }) end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Servers enabled here are global (all their filetypes). Language-specific
      -- servers are enabled from ftplugin/<ft>.lua via `vim.lsp.enable`.
      ---@type table<string, vim.lsp.Config>
      local servers = {
        -- gopls serves go/gomod/gowork/gosum.
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              completeUnimported = true,
              usePlaceholders = true,
              staticcheck = true,
            },
          },
        },

        -- Special Lua config, as recommended by the Neovim help docs.
        lua_ls = {
          on_init = function(client)
            client.server_capabilities.documentFormattingProvider = false -- formatting is done by stylua

            if client.workspace_folders then
              local path = client.workspace_folders[1].name
              if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
            end

            local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
            client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
              runtime = {
                version = 'LuaJIT',
                path = { 'lua/?.lua', 'lua/?/init.lua' },
              },
              workspace = {
                checkThirdParty = false,
                -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
                --  See https://github.com/neovim/nvim-lspconfig/issues/3189
                library = vim.api.nvim_get_runtime_file('', true),
              },
            })
          end,
          ---@type lspconfig.settings.lua_ls
          settings = {
            Lua = {
              format = { enable = false }, -- formatting is done by stylua
            },
          },
        },
      }

      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },
}
