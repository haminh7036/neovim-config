return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "go", "gomod", "gosum", "gowork" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {
          settings = {
            gopls = {
              staticcheck = true,
              analyses = {
                shadow = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
              usePlaceholders = true,
            },
          },
        },
      },
      mason_bundles = {
        go = {
          filetypes = { "go", "gomod", "gowork" },
          packages = {
            { "gopls", bin = "go" },
            { "goimports", bin = "go" },
            { "gofumpt", bin = "go" },
            "golangci-lint",
            { "delve", bin = "go" },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        go = { "goimports", "gofumpt" },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        go = { "golangcilint" },
      },
    },
  },
  -- Mở rộng DAP cho Go qua Delve (dlv)
  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {},
    keys = {
      {
        "<leader>dgt",
        function()
          require("dap-go").debug_test()
        end,
        ft = "go",
        desc = "Debug Nearest Go Test",
      },
      {
        "<leader>dgl",
        function()
          require("dap-go").debug_last_test()
        end,
        ft = "go",
        desc = "Debug Last Go Test",
      },
    },
  },
}
