return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "php", "php_only", "phpdoc", "blade" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        intelephense = {
          settings = {
            intelephense = {
              telemetry = { enabled = false },
              files = { maxSize = 1000000 },
            },
          },
        },
      },
      mason_bundles = {
        php = {
          filetypes = { "php", "blade" },
          packages = {
            { "intelephense", bin = "npm" },
            { "blade-formatter", bin = "npm" },
            "php-debug-adapter",
            { "pint", bin = "composer" },
            { "php-cs-fixer", bin = "php" },
            { "phpstan", bin = "php" },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        php = { "pint", "php_cs_fixer", stop_after_first = true },
        blade = { "blade-formatter" },
      },
      -- Thời gian chờ dài hơn mặc định vì pint/php-cs-fixer/blade-formatter khởi động chậm hơn
      timeout_by_ft = {
        php = 2000,
        blade = 1500,
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        php = { "phpstan" },
      },
      linter_overrides = {
        -- Bổ sung giới hạn RAM 2G và bọc pcall cho parser để tránh lỗi crash khi phpstan xuất cảnh báo ngoài JSON
        phpstan = function(orig)
          local copy = vim.tbl_extend("force", {}, orig)
          local args = vim.list_extend({}, orig.args or {})
          if not vim.tbl_contains(args, "--memory-limit=2G") then
            table.insert(args, "--memory-limit=2G")
          end
          copy.args = args

          local orig_parser = orig.parser
          copy.parser = function(output, bufnr, linter_cwd)
            local ok, diags = pcall(orig_parser, output, bufnr, linter_cwd)
            if ok and type(diags) == "table" then
              return diags
            end
            return {}
          end
          return copy
        end,
      },
    },
  },
  {
    "mfussenegger/nvim-dap",
    opts = {
      adapters = {
        php = {
          type = "executable",
          command = "node",
          args = { vim.fn.stdpath("data") .. "/mason/packages/php-debug-adapter/extension/out/phpDebug.js" },
        },
      },
      configurations = {
        php = {
          {
            type = "php",
            request = "launch",
            name = "Listen for Xdebug (Local)",
            port = 9003,
          },
          {
            type = "php",
            request = "launch",
            name = "Listen for Xdebug (Docker /var/www/html)",
            port = 9003,
            pathMappings = {
              ["/var/www/html"] = "${workspaceFolder}",
            },
          },
        },
      },
    },
  },
}
