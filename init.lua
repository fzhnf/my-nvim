--[[
    If you don't know anything about Lua, I recommend taking some time to read
    through a guide. One possible example which will only take 10-15 minutes: -
    https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as
    a reference for how Neovim integrates Lua. - :help lua-guide - (or HTML
    version): https://neovim.io/doc/user/lua-guide.html

  run AND READ `:help`. This will open up a help window with some basic
  information about reading, navigating and searching the builtin help
  documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp
    documentation, which is very useful when you're not exactly sure of what
    you're looking for.

If you experience any errors, run `:checkhealth` for more info.

-- folke with the LazyVim i references a lot as the ideal IDE, Echanovski with
-- the `vim.pack` updates that made me attempt to try out more minimalist to
-- get entitled as one of the pure neovim, even though at current state i gave
-- up, and went to use `lz.n` to be more convenient and less maintaining lua
-- code that not in my field of knowledge yet. (QAQ) - TG
--]]

-- Enable faster startup by caching compiled Lua modules
vim.loader.enable()

-- Enable experimental ui2 (used by tiny-cmdline)
require('vim._core.ui2').enable {}

local loaded_skip = {
  'netrw',
  'netrwPlugin',
  'netrwSettings',
  'netrwFileHandlers',
  'matchit',
  'matchparen',
  'zipPlugin',
  'gzip',
  'tarPlugin',
  'tutor_mode_plugin',
}
for _, plugin in ipairs(loaded_skip) do
  vim.g['loaded_' .. plugin] = 1
end

-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options
-- ============================================================

require 'configs.options'

-- ============================================================
-- SECTION 2: KEYMAPS & AUTOCMDS
-- basic keymaps, basic autocmds
-- ============================================================

require 'configs.keymaps'
require 'configs.autocmds'

-- ============================================================
-- SECTION 3: PLUGIN MANAGER INTRO
-- vim.pack, build hooks, lz.n
-- ============================================================
require 'configs.vimpack'

--[[
[lz.n]
A dead simple lazy-loading library used to provide a convenient API for
lazy-loading without witchcrafting with hands, copying example, or generative
AI.

Should I lazy-load plugins?

It should be a plugin author's responsibility to ensure their plugin doesn't
unnecessarily impact startup time, not yours! Regardless, the current status
quo is horrible, and some authors may not have the will or capacity to improve
their plugins' startup impact.

--]]

-- default function used to load plugins.
vim.g.lz_n = {
  ---@type fun(name: string)
  load = vim.cmd.packadd,
}

-- Make sure you add lz.n first.
vim.pack.add { 'https://github.com/lumen-oss/lz.n' }

require('lz.n').load 'plugins'
