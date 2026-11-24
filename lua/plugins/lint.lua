-- Linter async chạy nền không chặn UI; các ngôn ngữ mở rộng cấu hình qua lua/plugins/lang/
return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufWritePost", "BufReadPost", "InsertLeave" },
    keys = {
      {
        "<leader>cL",
        function()
          require("lint").try_lint()
        end,
        desc = "Lint Buffer",
      },
    },
    opts = {
      linters_by_ft = {},
      linter_overrides = {},
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft or {}

      for name, override_fn in pairs(opts.linter_overrides or {}) do
        if lint.linters[name] then
          lint.linters[name] = override_fn(lint.linters[name])
        end
      end

      -- clear = true: tránh đăng ký trùng autocmd khi nạp lại cấu hình
      local lint_augroup = vim.api.nvim_create_augroup("nvim_lint", { clear = true })

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
        group = lint_augroup,
        callback = function()
          if not vim.g.auto_saving then
            lint.try_lint(nil, { ignore_errors = true })
          end
        end,
      })

      -- Chỉ chạy các linter hỗ trợ stdin khi thoát Insert mode
      vim.api.nvim_create_autocmd({ "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          lint.try_lint(nil, { filter = "stdin", ignore_errors = true })
        end,
      })
    end,
  },
}
