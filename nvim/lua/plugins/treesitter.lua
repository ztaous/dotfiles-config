return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      ts.install({
        "lua",
        "c",
        "cpp",
        "python",
        "rust",
        "sql",
        "javascript",
        "typescript",
        "tsx",
        "html",
        "angular",
        "css",
        "scss",
        "json",
        "yaml",
        "dockerfile",
        "bash",
        "cmake",
        "java",
        "kotlin",
        "go",
        "vhdl",
        "asm",
      })

      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
