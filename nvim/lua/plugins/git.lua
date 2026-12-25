local targets = require("config.git_targets")

local function action(name)
  return function()
    require("gitsigns")[name]()
  end
end

local function navigate(key, direction)
  return function()
    if vim.wo.diff then
      vim.cmd.normal({ key, bang = true })
    else
      require("gitsigns").nav_hunk(direction)
    end
  end
end

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "Gitsigns",
    init = require("config.git_review"),
    keys = {
      { "]c", navigate("]c", "next"), desc = "Next Git hunk" },
      { "[c", navigate("[c", "prev"), desc = "Previous Git hunk" },
      { "<leader>gh", action("preview_hunk"), desc = "Git hunk preview" },
      { "<leader>gs", action("stage_hunk"), desc = "Git stage hunk" },
      { "<leader>gS", action("stage_buffer"), desc = "Git stage file" },
      { "<leader>gr", action("reset_hunk"), desc = "Git reset hunk" },
      { "<leader>gd", "<cmd>vertical Gitsigns diffthis<cr>", desc = "Git: diff file" },
      { "<leader>gD", "<cmd>Gitsigns diff HEAD<cr>", desc = "Git: review uncommitted changes" },
      { "<leader>gR", targets.unpushed, desc = "Git: review unpushed changes" },
      { "<leader>gP", targets.branch, desc = "Git: review whole branch" },
      { "<leader>gB", "<cmd>Gitsigns blame<cr>", desc = "Git: blame" },
    },
  },
}
