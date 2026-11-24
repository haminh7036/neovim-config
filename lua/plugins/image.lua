return {
  {
    "3rd/image.nvim",
    build = false,
    ft = { "markdown", "vimwiki" },
    opts = {
      -- Dùng cấu hình mặc định của image.nvim (backend kitty và processor magick_cli)
      -- Bật window_overlap_clear_enabled = true nếu popup float che ảnh bị lem
    },
  },
}
