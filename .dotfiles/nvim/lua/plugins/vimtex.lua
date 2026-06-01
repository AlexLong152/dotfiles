return {
  "lervag/vimtex",
  config = function()
    -- Set Zathura as the default PDF viewer
    vim.g.vimtex_view_method = "zathura"
    -- Disable quickfix window for errors and warnings
    vim.g.vimtex_quickfix_mode = 0
  end,
}
