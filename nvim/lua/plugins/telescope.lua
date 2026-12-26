local function project_picker(name)
  return function()
    require("telescope.builtin")[name]({ cwd = require("config.root").get() })
  end
end

return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", project_picker("find_files"), desc = "Find files" },
      { "<leader>fg", project_picker("live_grep"), desc = "Find grep" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Find recent" },
      { "<leader>fb", "<cmd>Telescope buffers initial_mode=normal<cr>", desc = "Find buffers" },
      { "<leader>Ls", "<cmd>Telescope lsp_document_symbols<cr>", desc = "LSP symbols (doc)" },
      { "<leader>LS", "<cmd>Telescope lsp_workspace_symbols<cr>", desc = "LSP symbols (workspace)" },
    },
    config = function()
      local actions = require("telescope.actions")
      require("telescope").setup({
        defaults = {
          initial_mode = "insert",
          mappings = { n = { ["d"] = actions.delete_buffer } },
        },
      })
    end,
  },
}
