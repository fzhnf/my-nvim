-- [[ Intro to `vim.pack` ]]
-- `vim.pack` is a new plugin manager built into Neovim,
--  which provides a Lua interface for installing and managing plugins.
--
--  See `:help vim.pack`, `:help vim.pack-examples` or the
--  excellent blog post from the creator of vim.pack and mini.nvim:
--  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
--
--  To inspect plugin state and pending updates, run
--    :lua vim.pack.update(nil, { offline = true })
--
--  To update plugins, run
--    :lua vim.pack.update()
--
--
--  Throughout the rest of the config there will be examples
--  of how to install and configure plugins using `vim.pack`.
--
-- This autocommand runs after a plugin is installed or updated and
--  runs the appropriate build command for that plugin if necessary.
--
local builder = require 'helper.run_build'

-- See `:help vim.pack-events`
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'markdown-preview.nvim' then
      if not ev.data.active then vim.cmd.packadd { args = { 'markdown-preview.nvim' }, bang = true } end
      local cwd = vim.fn.getcwd()
      vim.fn['mkdp#util#install_sync']()
      vim.cmd('lcd ' .. vim.fn.fnameescape(cwd))
      return
    end

    if name == 'fff' then
      if not ev.data.active then vim.cmd.packadd { args = { 'fff' }, bang = true } end
      require('fff.download').download_or_build_binary()
      return
    end

    if name == 'nvimesweeper' then
      if not ev.data.active then vim.cmd.packadd { args = { 'nvimesweeper' }, bang = true } end
      local native = require 'nvimesweeper.native'
      if native.prefetch then native.prefetch() end
      return
    end

    if name == 'LuaSnip' then
      if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then builder.run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
      return
    end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end
  end,
})
