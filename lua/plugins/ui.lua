local vp = require 'helper.vimpack'

return {
  {
    vp.gh 'nvim-mini/mini.icons',
    enabled = function() return vim.g.have_nerd_font end,
    after = function()
      require('mini.icons').setup()
      MiniIcons.mock_nvim_web_devicons()
    end,
  },
  {
    vp.gh 'nvim-mini/mini.statusline',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function()
      local statusline = require 'mini.statusline'

      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- disable builtin mode display when there is statusline
      vim.o.showmode = false

      -- Show pending keys (partial motions like "d5") in the statusline via %S
      vim.o.showcmdloc = 'statusline'

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function() return '%S %2l:%-2v' end

      -- Show macro recording (q..q) in the mode section
      local section_mode = statusline.section_mode
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_mode = function(args)
        local mode, hl = section_mode(args)
        local reg = vim.fn.reg_recording()
        if reg ~= '' then return mode .. ' 󰆃 ' .. reg, hl end
        return mode, hl
      end
    end,
  },
  {
    vp.gh 'nvim-mini/mini.tabline',
    lazy = false,
    after = function()
      require('mini.tabline').setup {
        show_icons = true,
        tabpage_section = 'left',
      }
    end,
    keys = {
      {
        '<leader>uA',
        function() vim.o.showtabline = vim.o.showtabline == 0 and 2 or 0 end,
        desc = 'Toggle t[A]bline',
      },
    },
  },
  {
    vp.gh 'j-hui/fidget.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function() require('fidget').setup {} end,
  },
  {
    vp.gh 'rachartier/tiny-cmdline.nvim',
    event = 'CmdlineEnter',
    after = function()
      vim.o.cmdheight = 0
      ---@diagnostic disable-next-line: missing-fields
      require('tiny-cmdline').setup { on_reposition = require('tiny-cmdline').adapters.blink }
    end,
  },
  {
    vp.gh 'lukas-reineke/indent-blankline.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function() require('ibl').setup { exclude = { filetypes = { 'dashboard' } } } end,
    keys = {
      {
        '<leader>ug',
        function() require('ibl').update { enabled = not require('ibl.config').get_config(-1).enabled } end,
        desc = 'Toggle indent [G]uides',
      },
    },
  },
  {
    -- ============================================================
    -- PICKER
    -- mini.pick
    -- ============================================================
    vp.gh 'nvim-mini/mini.pick',
    after = function()
      -- `setup()` also sets `vim.ui.select`, so code actions / LSP symbols / any other
      -- select prompt goes through mini.pick instead of the bare `inputlist` default.
      require('mini.pick').setup {
        window = {
          config = function()
            local height, width = math.floor(0.618 * vim.o.lines), math.floor(0.618 * vim.o.columns)
            return {
              anchor = 'NW',
              height = height,
              width = width,
              row = math.floor(0.5 * (vim.o.lines - height)),
              col = math.floor(0.5 * (vim.o.columns - width)),
            }
          end,
        },
      }
    end,
  },
  {
    vp.gh 'nvimdev/dashboard-nvim',
    -- The plugin only makes sense on a bare `nvim` with no file arguments.
    enabled = vim.fn.argc() == 0,
    event = 'UIEnter',
    after = function()
      local picker = require 'mini.pick'

      local center = {
        {
          icon = '󰈞  ',
          desc = 'Find File',
          key = 'f',
          action = function()
            require('lz.n').trigger_load 'fff'
            require('fff').find_files()
          end,
        },
        { icon = '󰝒  ', desc = 'New File', key = 'n', action = function() vim.cmd.enew() end },
        {
          icon = '󰱼  ',
          desc = 'Find Text',
          key = 'g',
          action = function()
            require('lz.n').trigger_load 'fff'
            require('fff').live_grep()
          end,
        },
        {
          icon = '󰄉  ',
          desc = 'Recent Files',
          key = 'r',
          action = function() picker.start { source = { name = 'Recent Files', items = vim.v.oldfiles } } end,
        },
        {
          icon = '󰒓  ',
          desc = 'Config',
          key = 'c',
          action = function() picker.builtin.files({}, { source = { cwd = vim.fn.stdpath 'config' } }) end,
        },
        { icon = '󰈆  ', desc = 'Quit', key = 'q', action = 'q' },
      }

      pcall(function() require('lz.n').trigger_load 'persisted.nvim' end)
      local persisted_ok, persisted = pcall(require, 'persisted')
      local has_session = persisted_ok and vim.fn.filereadable(persisted.current()) == 1
      if has_session then
        table.insert(center, #center, {
          icon = '󰦛  ',
          desc = 'Restore Session',
          key = 's',
          action = function() persisted.load() end,
        })
      end

      local header = [[
        ⢰⡀⠀⣠⠀⠀⠀⠀⠀⠀⢀⣀⠀⠀⠀⠀⠀⢰⡀⢀⡆⠀⠀⠀⢀⡀⠀⠀⠀⠀⣆
⠀⠀⠀⠀⠀⠀⠀⠀⢀⡀⠀⠀⠀⠀⣀⣠⠄⠸⡷⠄⢹⡧⠀⢀⡀⠀⠀⠍⠛⠀⣀⣤⠤⠖⢸⡷⠀⣿⠆⠀⢀⠀⢳⠀⠀⠀⠀⣿⠆⠀⠀⠀⠀⠀⠀⣀
⠀⠀⠀⠀⠀⠀⠀⠀⠭⠛⢁⡠⠚⢉⠀⡖⡄⠀⢷⠀⠸⡇⠀⠀⠻⠀⠀⣠⠔⠋⢁⢠⢰⠀⠀⣧⠀⢸⡄⢠⠂⢀⢠⢠⠀⠴⡦⢸⡄⠀⡠⠁⠀⠷⡼⠁
⠀⠀⠀⠀⢀⡀⡰⡆⠀⠀⠁⠀⠀⠀⠛⠛⠁⠀⢸⡆⠀⣷⠀⠀⠰⢄⠈⠁⠀⠀⠙⠞⠚⠀⠀⢻⠀⠸⡇⠺⠂⠸⡼⠾⠀⠁⠀⠘⣇⠀⣷⠂⠀⠀⣠⣄⡀⢸⣦
⠀⠀⠀⠀⠈⠿⠇⠀⠀⡀⠾⢿⠿⣷⣶⣀⣀⣀⢸⡇⠀⢸⡀⠀⠿⠏⢀⣾⡿⣿⣶⣶⣶⣆⣀⢸⡇⠀⣇⠀⢀⠀⠀⣆⠀⢾⡆⠀⣿⠀⠀⠀⠀⠰⠶⠉⠀⠀⣷⡀
⠀⠀⡐⠁⠀⠀⢁⠀⡼⠛⣦⣤⣤⡶⠛⠋⠛⠉⠁⡇⠀⢸⡇⠀⣤⡀⠀⠻⢦⣀⣠⣼⠿⠛⠁⠸⡇⠀⢻⢀⣾⠃⠀⢻⡄⠘⣧⠀⢻⠀⠀⣤⡄⠀⠀⡠⠀⣀⠘⡧
⠀⠀⡟⠁⠀⡠⠛⠁⣧⡀⠈⢉⠋⠐⠟⠀⠀⠀⢀⡇⡠⠈⡇⠀⠉⠁⣠⣴⢿⢿⣧⠐⠛⢀⠀⣠⠇⢠⢸⢸⢿⠀⠀⢸⣇⠀⢘⡆⢸⠂⣼⠀⠻⠶⠞⠻⠾⠛⠿⠃
⢀⠌⠠⠐⢋⣴⠾⠛⠛⠛⢇⠃⠀⠀⠛⣡⣴⠾⠛⢱⡥⠀⠁⢀⣴⡾⢋⠀⠃⠀⠁⠈⣻⣷⠟⠋⢀⠈⢮⡾⡘⢷⣶⢯⠚⠛⠛⠀⣨⣤⣾⢷⣦⠀⠀⢀⡀⠰⢷
⠸⣦⣤⡴⠛⠁⣴⡴⢷⠀⢸⠀⢀⣠⡾⠋⢠⠃⢠⡀⢀⣠⣴⠟⠋⢠⡁⢸⠀⢀⣴⠟⠉⠀⠀⢠⣂⠀⠀⢀⡟⠃⠀⡆⠀⢀⣴⠞⠋⣰⠁⠀⣀⠔⠁⠁⣠⠴⠚⠋
⠀⠈⠁⠀⠀⠀⠀⠀⠀⠀⠈⠛⠛⠁⠀⠀⠘⠃⠈⠛⠛⠉⠀⠀⠀⠘⠁⠈⠛⠛⠁⠀⠀⠀⠀⠈⠁⠀⠀⠓⠚⠀⠀⠘⠛⠋⠁⠀⠀⠛⠁⠀⠀⠀⠀⠐⠁
]]

      require('dashboard').setup {
        theme = 'doom',
        config = {
          header = vim.split(header, '\n'),
          center = center,
          vertical_center = true,
        },
      }

      vim.api.nvim_set_hl(0, 'DashboardHeader', { link = 'String' })
      vim.api.nvim_set_hl(0, 'DashboardIcon', { link = 'Type' })
      vim.api.nvim_set_hl(0, 'DashboardDesc', { link = 'Function' })
      vim.api.nvim_set_hl(0, 'DashboardKey', { link = 'Keyword' })

      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'dashboard' },
        callback = function(ev)
          local win = vim.iter(vim.api.nvim_list_wins()):find(function(w) return vim.api.nvim_win_get_buf(w) == ev.buf end)
          if win then vim.wo[win].fillchars = 'eob: ' end
        end,
      })

      require('dashboard'):instance()
    end,
  },
}
