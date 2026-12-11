local M = {}

---Register a plugin with `vim.pack` (install/update/lockfile) and return the
---pack name that `lz.n` uses for loading.
---@param prefix string
---@param repo string "owner/repo"
---@param opts? { name?: string, version?: string|vim.VersionRange }
---@return string
local function add(prefix, repo, opts)
  opts = opts or {}
  local name = opts.name or vim.fs.basename((repo:gsub('%.git$', '')))
  -- `load = function() end` registers/installs with vim.pack but keeps the
  -- plugin off the runtimepath, so it is not sourced during startup. lz.n's
  -- `:packadd` at the actual trigger is what loads it (eager ones at startup).
  vim.pack.add({ { src = prefix .. repo, name = name, version = opts.version } }, { confirm = false, load = function() end })
  return name
end

---Because most plugins are hosted on GitHub, you can use this helper to both
---register the plugin with `vim.pack` and get the name `lz.n` expects.
---@param repo string "owner/repo"
---@param opts? { name?: string, version?: string|vim.VersionRange }
---@return string
function M.gh(repo, opts) return add('https://github.com/', repo, opts) end

-- Also for Codeberg as the second platform with most plugins
---@param repo string "owner/repo"
---@param opts? { name?: string, version?: string|vim.VersionRange }
---@return string
function M.cb(repo, opts) return add('https://codeberg.org/', repo, opts) end

return M
