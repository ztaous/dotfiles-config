local servers = {
  "angularls",
  "bashls",
  "jdtls",
  "kotlin_lsp",
  "lua_ls",
  "pyright",
  "rust_analyzer",
  "sqls",
  "vtsls",
}

return {
  {
    "mason-org/mason.nvim",
    lazy = false,
    config = function()
      local node = vim.fn.expand("~/.local/share/dotfiles/editor/node/bin")
      if vim.fn.executable(node .. "/node") == 1 then
        vim.env.PATH = node .. ":" .. vim.env.PATH
      end
      require("mason").setup({ PATH = "prepend" })

      local registry = require("mason-registry")
      local tools = {
        "clang-format",
        "ktlint",
        "prettier",
        "ruff",
        "shellcheck",
        "shfmt",
        "sqlfluff",
        "stylua",
      }

      registry:on("package:install:failed", vim.schedule_wrap(function(package)
        vim.notify("Could not install " .. package.name .. ". See :MasonLog", vim.log.levels.ERROR)
      end))
      registry.refresh(function(success)
        if not success then
          vim.notify("Could not refresh the tool registry. See :MasonLog", vim.log.levels.WARN)
          return
        end

        for _, name in ipairs(tools) do
          local package = registry.get_package(name)
          if not package:is_installed() then
            package:install()
          end
        end
      end)
    end,
  },

  {
    "mason-org/mason-lspconfig.nvim",
    lazy = false,
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = servers,
      automatic_enable = false,
    },
  },

  {
    "neovim/nvim-lspconfig",
    lazy = true,
    config = function()
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
            telemetry = { enable = false },
            hint = { enable = true },
          },
        },
      })

      vim.lsp.config("angularls", {
        filetypes = { "html", "htmlangular" },
        workspace_required = true,
      })

      vim.diagnostic.config({ virtual_text = true, severity_sort = true })

      local group = vim.api.nvim_create_augroup("user_lsp", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        callback = function(args)
          local bufnr = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end

          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          map("n", "gd", vim.lsp.buf.definition, "Go to definition")
          map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")

          if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
            map("i", "<C-Space>", vim.lsp.completion.get, "Trigger completion")
          end

          if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
          end
        end,
      })

      vim.lsp.enable(servers)
      vim.lsp.enable("clangd")
    end,
  },
}
