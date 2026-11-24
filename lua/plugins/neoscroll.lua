return {
  {
    "karb94/neoscroll.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<C-u>",
        function()
          require("neoscroll").ctrl_u({ duration = 250, info = "center" })
        end,
        mode = { "n", "x" },
        desc = "Scroll Up and Center",
      },
      {
        "<C-d>",
        function()
          require("neoscroll").ctrl_d({ duration = 250, info = "center" })
        end,
        mode = { "n", "x" },
        desc = "Scroll Down and Center",
      },
    },
    config = function()
      require("neoscroll").setup({
        mappings = { "<C-b>", "<C-f>", "<C-y>", "<C-e>", "zt", "zz", "zb" },
        hide_cursor = true, -- Ẩn con trỏ khi đang cuộn để tránh nháy
        stop_eof = true, -- Dừng cuộn khi hết file
        use_local_scrolloff = false,
        respect_scrolloff = false,
        cursor_scrolls_alone = true,
        easing = "quadratic", -- Hàm easing bậc 2 cho bước cuộn
        performance_mode = false,
        post_hook = function(info)
          if info == "center" then
            vim.cmd("normal! zz")
          end
        end,
      })
    end,
  },
}
