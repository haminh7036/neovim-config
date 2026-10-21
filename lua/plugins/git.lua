return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      on_attach = function(bufnr)
        local gs = require("gitsigns")

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Điều hướng
        map("n", "]c", function()
          if vim.wo.diff then return "]c" end
          vim.schedule(function() gs.next_hunk() end)
          return "<Ignore>"
        end, { expr = true, desc = "Next Git Hunk" })

        map("n", "[c", function()
          if vim.wo.diff then return "[c" end
          vim.schedule(function() gs.prev_hunk() end)
          return "<Ignore>"
        end, { expr = true, desc = "Prev Git Hunk" })

        -- Hành động
        map("n", "<leader>gs", gs.stage_hunk, { desc = "Stage Hunk" })
        map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset Hunk" })
        map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview Hunk" })
        map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, { desc = "Blame Line" })
        map("n", "<leader>gd", gs.diffthis, { desc = "Diff File" })
        map("n", "<leader>ub", gs.toggle_current_line_blame, { desc = "Toggle Line Blame" })
      end,
    },
  },

  -- Quản lý & giải quyết Git conflict trực tiếp trong buffer
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      default_mappings = {
        ours = "<leader>gco",
        theirs = "<leader>gct",
        none = "<leader>gc0",
        both = "<leader>gcb",
        next = "]x",
        prev = "[x",
      },
      default_commands = true,
      -- Plugin gọi vim.diagnostic.disable() đã bị xóa ở Neovim 0.12 → lỗi mỗi lần redraw.
      -- Tắt option này, tự ẩn diagnostics qua User autocmd trong config bên dưới.
      disable_diagnostics = false,
      highlights = {
        incoming = "DiffAdd",
        current = "DiffText",
      },
    },
    config = function(_, opts)
      require("git-conflict").setup(opts)
      local group = vim.api.nvim_create_augroup("GitConflictDiagnostics", { clear = true })

      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "GitConflictDetected",
        callback = function()
          local bufnr = vim.api.nvim_get_current_buf()
          vim.diagnostic.enable(false, { bufnr = bufnr })
          vim.keymap.set("n", "<leader>gcn", "<cmd>GitConflictNextConflict<cr>", { buffer = bufnr, desc = "Git Conflict: Next Conflict" })
          vim.keymap.set("n", "<leader>gcp", "<cmd>GitConflictPrevConflict<cr>", { buffer = bufnr, desc = "Git Conflict: Previous Conflict" })
          local ok, wk = pcall(require, "which-key")
          if ok then
            wk.add({ { "<leader>gc", group = "Conflict", buffer = bufnr } })
          end
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "GitConflictResolved",
        callback = function()
          local bufnr = vim.api.nvim_get_current_buf()
          vim.diagnostic.enable(true, { bufnr = bufnr })
          local maps = { "<leader>gco", "<leader>gct", "<leader>gcb", "<leader>gc0", "<leader>gcn", "<leader>gcp", "]x", "[x" }
          for _, lhs in ipairs(maps) do
            pcall(vim.keymap.del, "n", lhs, { buffer = bufnr })
            pcall(vim.keymap.del, "v", lhs, { buffer = bufnr })
          end
        end,
      })
    end,
  },

  -- Xem Git Diff & 3-Way Merge dạng Side-by-Side
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
    keys = {
      { "<leader>gD", "<cmd>DiffviewOpen<cr>", desc = "Diffview Open" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview File History" },
    },
  },
}
