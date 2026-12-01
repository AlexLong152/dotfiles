return {
  "zbirenbaum/copilot.lua",
  enabled = false, -- Copilot disabled; set to true (and re-add the LazyVim ai.copilot extra) to re-enable
  opts = {
    -- Inline ghost-text suggestions

    copilot_node_command = "/home/alexander/.nvm/versions/node/v22.19.0/bin/node",
    filetypes = {
      -- enable for all filetypes except .tex files
      ["*"] = true,
      python = true,
      tex = false,
      latex = false,
    },
    suggestion = {
      enabled = true,
      auto_trigger = true, -- show suggestions automatically
      multiline = true,
      keymap = {
        accept = "<C-Space>", -- accept inline suggestion
        -- next = "<Right>", -- cycle forward
        -- prev = "<Left>", -- cycle backward
        dismiss = "<C-e>", -- dismiss inline suggestion
        accept_word = false,
        accept_line = false,
      },
    },

    -- Copilot panel for multi-line / full previews
    panel = { enabled = false },
  },

  config = function(_, opts)
    require("copilot").setup(opts)
  end,
}
