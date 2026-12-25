return {
  {
    "stevearc/conform.nvim",
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format()
        end,
        desc = "Format buffer",
      },
    },
    opts = function()
      return {
        default_format_opts = {
          lsp_format = "fallback",
          timeout_ms = 10000,
        },
        formatters = {
          ktlint = {
            cwd = require("conform.util").root_file({ ".editorconfig" }),
          },
        },
        formatters_by_ft = {
          c = { "clang-format" },
          cpp = { "clang-format" },
          go = { "gofmt" },
          rust = { "rustfmt" },
          python = { "ruff_format" },
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          lua = { "stylua" },
          sh = { "shfmt" },
          kotlin = { "ktlint" },
          sql = { "sqlfluff" },
          html = { "prettier" },
          htmlangular = { "prettier" },
          css = { "prettier" },
          scss = { "prettier" },
          json = { "prettier" },
          jsonc = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
        },
      }
    end,
  },
}
