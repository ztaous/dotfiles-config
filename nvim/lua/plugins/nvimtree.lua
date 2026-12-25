return {
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },

    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile", "NvimTreeCollapse" },
    keys = {
      {
        "<leader>e",
        function()
          if vim.t.git_review then
            vim.cmd.GitReviewToggleFiles()
          else
            vim.cmd.NvimTreeToggle()
          end
        end,
        desc = "Explorer",
      },
    },

    opts = {
      hijack_netrw = true,
      view = {
        width = 34,
        preserve_window_proportions = true,
      },
      actions = {
        open_file = {
          quit_on_open = true,
          resize_window = false,
        },
      },

      renderer = { group_empty = true },
      filters = { dotfiles = false },

      sync_root_with_cwd = true,
      update_focused_file = {
        enable = true,
        update_root = false,
      },
    },
  },
}
