return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
  ft = { "markdown" },
  init = function()
    -- Neovim's markdown treesitter query conceals code fences (``` and the
    -- language, e.g. ```python) whenever conceallevel > 0. Rebuild the query
    -- without those conceal directives so the fences are always visible.
    local files = vim.treesitter.query.get_files("markdown", "highlights")
    local parts = {}
    for _, file in ipairs(files) do
      parts[#parts + 1] = table.concat(vim.fn.readfile(file), "\n")
    end
    local query = table.concat(parts, "\n")
    local conceal = '%s*%(#set! conceal ""%)%s*%(#set! conceal_lines ""%)'
    query = query:gsub("(%(fenced_code_block_delimiter%) @markup%.raw%.block)" .. conceal, "%1")
    query = query:gsub("(%(language%) @label)" .. conceal, "%1")
    vim.treesitter.query.set("markdown", "highlights", query)
  end,
  opts = {
    win_options = {
      -- keep conceal off while editing (matches the markdown autocmd in config/autocmds.lua)
      conceallevel = { default = 0 },
    },
    code = {
      -- show the ``` fences and language (e.g. ```python) as plain text
      conceal_delimiters = false, -- don't hide ``` / language
      language = false, -- don't draw an icon/name over the opening fence
      border = "none", -- don't hide or draw over the fence lines
    },
  },
}
