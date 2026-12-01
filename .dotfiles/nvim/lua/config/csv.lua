-- Open .csv files in sc-im (inside a terminal buffer) instead of as text.
-- When sc-im exits, the terminal buffer is closed; if it was the only
-- buffer, Neovim quits.
local group = vim.api.nvim_create_augroup("csv_scim", { clear = true })

vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  pattern = "*.csv",
  callback = function(args)
    local csv_buf = args.buf
    local file = vim.api.nvim_buf_get_name(csv_buf)

    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(csv_buf) then
        return
      end
      local win = vim.fn.bufwinid(csv_buf)
      if win == -1 then
        return
      end

      vim.api.nvim_set_current_win(win)
      local term_buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_win_set_buf(win, term_buf)
      vim.api.nvim_buf_delete(csv_buf, { force = true })

      vim.fn.jobstart({ "sc-im", file }, {
        term = true,
        on_exit = function()
          vim.schedule(function()
            local others = vim.tbl_filter(function(b)
              return b ~= term_buf and vim.bo[b].buflisted and vim.api.nvim_buf_is_loaded(b)
            end, vim.api.nvim_list_bufs())
            if #others == 0 then
              vim.cmd("qa")
            elseif vim.api.nvim_buf_is_valid(term_buf) then
              vim.api.nvim_buf_delete(term_buf, { force = true })
            end
          end)
        end,
      })
      vim.cmd("startinsert")
    end)
  end,
})
