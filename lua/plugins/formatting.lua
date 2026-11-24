return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format Buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        json = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
      },
      timeout_by_ft = {},
    },
    config = function(_, opts)
      local timeout_by_ft = opts.timeout_by_ft or {}
      opts.timeout_by_ft = nil
      opts.format_on_save = function(bufnr)
        -- Bỏ qua format khi auto_save đang ghi file ngầm
        if vim.g.auto_saving then
          return nil
        end
        local ft = vim.bo[bufnr].filetype
        return {
          timeout_ms = timeout_by_ft[ft] or 500,
          lsp_format = "fallback",
        }
      end
      require("conform").setup(opts)
    end,
  },
}
