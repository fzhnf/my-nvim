-- Blade shares the PHP language setup; source it so blade-only sessions work
-- (`php.lua` is guarded, so the setup only runs once).
dofile(vim.fs.joinpath(vim.fn.stdpath 'config', 'ftplugin', 'php.lua'))
