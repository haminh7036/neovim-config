return {
  -- Đường kẻ thụt lề (indentation guides)
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│" },
      -- Đổi màu đường kẻ của khối thụt lề chứa con trỏ
      scope = {
        enabled = true,
        show_start = false,
        show_end = false,
      },
    },
  },
}
