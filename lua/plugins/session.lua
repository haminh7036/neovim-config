return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    init = function()
      -- Đóng nvim-tree và khôi phục CWD dự án trước khi ghi session để không lưu nhầm
      -- window rỗng hoặc thư mục thư viện ngoài
      vim.api.nvim_create_autocmd("User", {
        pattern = "PersistenceSavePre",
        callback = function()
          local api = package.loaded["nvim-tree.api"]
          if api then
            api.tree.close()
          end
          if
            vim.g.last_project_root
            and vim.fn.isdirectory(vim.g.last_project_root) == 1
            and vim.g.last_project_root ~= vim.fn.getcwd()
          then
            pcall(vim.fn.chdir, vim.g.last_project_root)
          end
        end,
      })

      -- Tự động kích hoạt lại filetype, Treesitter, LSP sau khi session được nạp
      vim.api.nvim_create_autocmd("User", {
        pattern = "PersistenceLoadPost",
        callback = function()
          local buf = vim.api.nvim_get_current_buf()
          if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" then
            if vim.bo[buf].filetype == "" then
              vim.cmd("filetype detect")
            end
            vim.api.nvim_exec_autocmds("BufReadPost", { buffer = buf })
          end
        end,
      })
    end,
    -- Phím tắt để khôi phục/quản lý session
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore Last Session",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't Save Session",
      },
    },
  },
}
