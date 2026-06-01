-- ~/.config/nvim/lua/plugins/ultisnips.lua
return {
  "SirVer/ultisnips",
  dependencies = {
    "hrsh7th/nvim-cmp", -- Ensure nvim-cmp is installed and loaded
  },
  config = function()
    -- Set the snippet directory
    vim.g.UltiSnipsSnippetDirectories = { "/home/alexander/.config/UltiSnips" }
    -- Set Ultisnips triggers
    vim.g.UltiSnipsExpandTrigger = "<tab>"
    vim.g.UltiSnipsJumpForwardTrigger = "<tab>"
    vim.g.UltiSnipsJumpBackwardTrigger = "<s-tab>"

    local cmp_status_ok, cmp = pcall(require, "cmp")
    if not cmp_status_ok then
      return -- If cmp failed to load, skip the mapping setup
    end

    -- Helper function for termcode replacement
    local t = function(str)
      return vim.api.nvim_replace_termcodes(str, true, true, true)
    end

    -- Helper function to check if there are words before the cursor
    local has_words_before = function()
      unpack = unpack or table.unpack
      local line, col = unpack(vim.api.nvim_win_get_cursor(0))
      if col == 0 then
        return false
      end
      local current_line = vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]
      return current_line:sub(col, col):match("%s") == nil
    end

    cmp.setup({
      mapping = {
        ["<Tab>"] = cmp.mapping(function(fallback)
          if vim.fn["UltiSnips#CanExpandSnippet"]() == 1 then
            return vim.fn.feedkeys(t("<Plug>(ultisnips_expand)"), "m")
          elseif cmp.visible() then
            cmp.select_next_item()
          elseif has_words_before() then
            cmp.complete()
          else
            fallback() -- otherwise, insert a literal Tab
          end
        end, { "i", "s" }),

        ["<S-Tab>"] = cmp.mapping(function(fallback)
          if vim.fn["UltiSnips#CanJumpBackwards"]() == 1 then
            return vim.fn.feedkeys(t("<Plug>(ultisnips_jump_backward)"), "m")
          elseif cmp.visible() then
            cmp.select_prev_item()
          else
            fallback()
          end
        end, { "i", "s" }),
      },
    })
  end,
}
