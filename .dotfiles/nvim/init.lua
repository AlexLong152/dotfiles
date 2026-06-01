-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
vim.o.number = true
vim.o.relativenumber = true
vim.g.python3_host_prog = "/home/alexander/env/bin/python3"
-- Load custom filetype configurations
require("config.filetype")

local lspconfig = require("lspconfig")
lspconfig.pyright.setup({
  -- command = { "pyright-langserver", "--stdio" },  -- already implied
  settings = {
    python = {
      pythonPath = "/home/alexander/env/bin/python3",
      analysis = {
        autoSearchPaths = true,
        diagnosticMode = "openFilesOnly",
        useLibraryCodeForTypes = true,
        extraPaths = { "/home/alexander/env/lib/python3.12/site-packages" },
      },
    },
  },
  handlers = {
    ["textDocument/publishDiagnostics"] = function() end,
  },
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function()
    vim.keymap.set("n", "/", function()
      local input = vim.fn.input("/")
      if input == "" then
        return
      end
      local pattern = input:gsub(" ", "\\_s\\+")
      vim.fn.setreg("/", pattern)
      vim.opt.hlsearch = true
      vim.cmd("normal! n")
    end, { buffer = true, desc = "Newline-agnostic search" })
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function()
    vim.keymap.set("n", "<localleader>lz", function()
      local root = vim.b.vimtex.root
      local name = vim.b.vimtex.name
      local pdf = root .. "/" .. name .. ".pdf"
      vim.fn.jobstart({ "zathura", pdf })
    end, { buffer = true, desc = "Open extra Zathura viewer" })
  end,
})
