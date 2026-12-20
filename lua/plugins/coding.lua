local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'nvim-mini/mini.ai',
    -- Better Around/Inside textobjects
    --
    -- Examples:
    --  - va)  - [V]isually select [A]round [)]paren
    --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
    --  - ci'  - [C]hange [I]nside [']quote
    --
    after = function()
      require('mini.ai').setup {
        -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
        mappings = {
          around_next = 'aa',
          inside_next = 'ii',
        },
        n_lines = 500,
      }
    end,
  },
  {
    vp.gh 'nvim-mini/mini.surround',
    -- Add/delete/replace surroundings (brackets, quotes, etc.)
    --
    -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
    -- - sd'   - [S]urround [D]elete [']quotes
    -- - sr)'  - [S]urround [R]eplace [)] [']
    after = function() require('mini.surround').setup() end,
  },
  {
    -- Move lines/selections with Alt+hjkl (defaults). See `:help mini.move`.
    vp.gh 'nvim-mini/mini.move',
    after = function() require('mini.move').setup() end,
  },
  {
    -- Premade snippets, loaded by LuaSnip when it starts.
    vp.gh 'rafamadriz/friendly-snippets',
    lazy = true,
  },
  {
    vp.gh('L3MON4D3/LuaSnip', { version = vim.version.range '2.*' }),
    event = 'InsertEnter',
    -- [[ Snippet Engine ]]
    before = function() require('lz.n').trigger_load 'friendly-snippets' end,
    after = function()
      require('luasnip').setup {}
      require('luasnip.loaders.from_vscode').lazy_load()
      require('luasnip.loaders.from_lua').lazy_load()
    end,
  },
  {
    -- Native library required by blink.pairs v0.6+.
    vp.gh 'saghen/blink.lib',
    lazy = true,
  },
  {
    -- Auto-pairing. The native lib is fetched before setup (no-op if present).
    vp.gh('saghen/blink.pairs', { version = vim.version.range '*' }),
    event = 'InsertEnter',
    before = function() require('lz.n').trigger_load 'blink.lib' end,
    after = function()
      require('blink.pairs').download():pwait(60000)
      require('blink.pairs').setup {}
    end,
  },
  {
    -- [[ Autocomplete Engine ]]
    vp.gh('saghen/blink.cmp', { version = vim.version.range '1.*' }),
    event = 'InsertEnter',
    before = function() require('lz.n').trigger_load 'LuaSnip' end,
    after = function()
      require('blink.cmp').setup {
        keymap = {
          -- 'default' (recommended) for mappings similar to built-in completions
          --   <c-y> to accept ([y]es) the completion.
          --    This will auto-import if your LSP supports it.
          --    This will expand snippets if the LSP sent a snippet.
          -- 'super-tab' for tab to accept
          -- 'enter' for enter to accept
          -- 'none' for no mappings
          --
          -- For an understanding of why the 'default' preset is recommended,
          -- you will need to read `:help ins-completion`
          --
          -- No, but seriously. Please read `:help ins-completion`, it is really good!
          --
          -- All presets have the following mappings:
          -- <tab>/<s-tab>: move to right/left of your snippet expansion
          -- <c-space>: Open menu or open docs if already open
          -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
          -- <c-e>: Hide menu
          -- <c-k>: Toggle signature help
          --
          -- See `:help blink-cmp-config-keymap` for defining your own keymap
          preset = 'default',

          -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
          --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
        },

        appearance = {
          -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
          -- Adjusts spacing to ensure icons are aligned
          nerd_font_variant = 'mono',
        },

        completion = {
          -- By default, you may press `<c-space>` to show the documentation.
          -- Optionally, set `auto_show = true` to show the documentation after a delay.
          documentation = { auto_show = false, auto_show_delay_ms = 500 },
        },

        sources = {
          default = { 'lsp', 'path', 'snippets' },
          -- blade-nav provides Laravel/Blade completions for these filetypes.
          per_filetype = {
            blade = { 'blade-nav', inherit_defaults = true },
            php = { 'blade-nav', inherit_defaults = true },
          },
          providers = {
            ['blade-nav'] = {
              name = 'blade-nav',
              module = 'blade-nav.integrations.blink',
            },
          },
        },

        snippets = { preset = 'luasnip' },

        -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
        -- which automatically downloads a prebuilt binary when enabled.
        --
        -- By default, we use the Lua implementation instead, but you may enable
        -- the rust implementation via `'prefer_rust_with_warning'`
        --
        -- See `:help blink-cmp-config-fuzzy` for more information
        fuzzy = { implementation = 'lua' },

        -- Shows a signature help window while you type arguments for a function
        signature = { enabled = true },
      }
    end,
  },
}
