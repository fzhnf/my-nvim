local lg_buf -- lazygit terminal buffer; nil = not started yet
local lg_prev -- buffer lazygit replaced in its window

local M = {}

function M.lazygit()
  local function restore(win) -- show what lazygit replaced
    if lg_prev and vim.api.nvim_buf_is_valid(lg_prev) then vim.api.nvim_win_set_buf(win, lg_prev) end
  end

  if vim.bo.filetype == 'fyler_finder' then vim.cmd 'wincmd p' end -- fyler's split must not host lazygit
  if vim.api.nvim_win_get_buf(0) == lg_buf then return restore(0) end

  if not (lg_buf and vim.api.nvim_buf_is_valid(lg_buf)) then
    lg_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_call(lg_buf, function() vim.fn.jobstart({ 'lazygit' }, { term = true }) end)
    -- q quits lazygit: put the file back in its window, then drop the dead terminal buffer
    vim.api.nvim_create_autocmd('TermClose', {
      buffer = lg_buf,
      callback = function()
        for _, win in ipairs(vim.fn.win_findbuf(lg_buf)) do
          restore(win)
        end
        if #vim.fn.win_findbuf(lg_buf) == 0 then vim.api.nvim_buf_delete(lg_buf, { force = true }) end
      end,
    })
  end

  lg_prev = vim.api.nvim_get_current_buf()
  vim.api.nvim_win_set_buf(0, lg_buf)
  vim.cmd 'startinsert'
end

return M
