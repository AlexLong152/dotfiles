-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Disable auto formatting and enable spellcheck for LaTeX files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "latex" },
  callback = function()
    vim.b.autoformat = false
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
  end,
})

-- Disable colorcolumn and any line length highlighting for Fortran files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "fortran", "*.f", "*.for", "*.f77" },
  callback = function()
    -- Disable all line length related settings
    vim.opt_local.colorcolumn = ""
    vim.opt_local.textwidth = 0
    vim.opt_local.wrap = false

    -- Disable Fortran-specific line length highlighting
    vim.g.fortran_free_source = 1
    vim.g.fortran_have_tabs = 1
    vim.g.fortran_more_precise = 1
    vim.g.fortran_do_enddo = 1

    -- Explicitly clear any syntax matching for long lines
    vim.cmd([[
      if exists('b:current_syntax') && b:current_syntax == 'fortran'
        syntax match fortranNormal ".*$"

        " Safe way to clear potential syntax groups without errors
        silent! syntax clear fortranLongLine
        silent! syntax clear fortranOutdated
        silent! syntax clear fortranTab
      endif
    ]])
  end,
})

-- Disable conceal for Markdown files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Treat constants.def files as Fortran files
vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
  pattern = {"constants.def"},
  command = "set filetype=fortran",
})
