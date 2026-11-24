return {
  -- Plugin duyệt cây thư mục (File Explorer)
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFile" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<cr>", silent = true, desc = "Toggle Explorer" },
    },
    init = function()
      -- Nạp sớm khi mở Neovim bằng đường dẫn thư mục (vd: `nvim .`), giữ lazy-load trong các trường hợp còn lại
      if vim.fn.argc(-1) == 1 then
        local stat = vim.uv.fs_stat(vim.fn.argv(0))
        if stat and stat.type == "directory" then
          vim.g.loaded_netrw = 1
          vim.g.loaded_netrwPlugin = 1
          require("nvim-tree")
        end
      end
    end,
    config = function()
      -- Cấu hình phím tắt cho nvim-tree
      local function my_on_attach(bufnr)
        local api = require("nvim-tree.api")

        local function opts(desc)
          return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
        end

        -- Tải các phím tắt mặc định của nvim-tree
        api.config.mappings.default_on_attach(bufnr)

        -- Đọc thư mục gốc động: root.lua có thể đổi cwd theo file đang mở,
        -- nên phải lấy tại thời điểm gọi thay vì chụp một lần lúc attach.
        local function get_root()
          return vim.fn.getcwd()
        end

        -- Mở node, chặn lùi ra ngoài thư mục gốc dự án khi đứng ở dòng root
        local function safe_open()
          local node = api.tree.get_node_under_cursor()
          if not node then
            return
          end

          -- Nếu đang đứng ở dòng đường dẫn gốc của dự án, chặn không cho thực hiện (tránh nvim-tree lùi ra cha)
          if node.absolute_path == get_root() then
            return
          end

          api.node.open.edit()
        end

        -- Đóng thư mục hiện tại hoặc thư mục cha, chặn vượt quá thư mục gốc dự án (CWD)
        local function safe_close_parent()
          local node = api.tree.get_node_under_cursor()
          if not node then
            return
          end

          -- Nếu con trỏ đang ở chính thư mục gốc dự án, chặn không cho lùi tiếp
          if node.absolute_path == get_root() then
            return
          end

          -- Nếu node là thư mục và đang mở, đóng nó lại
          if node.type == "directory" and node.open then
            api.node.open.edit()
            return
          end

          -- Nếu node đã đóng (hoặc là file), di chuyển lên cha của nó
          local parent = node.parent
          if parent then
            -- Nếu thư mục cha chính là thư mục gốc dự án, chỉ di chuyển lên chứ không đóng (tránh đổi root)
            if parent.absolute_path == get_root() then
              api.node.navigate.parent()
              return
            end

            -- Các trường hợp thư mục cha nằm trong dự án thì đóng bình thường
            api.node.navigate.parent_close()
          end
        end

        -- Các phím tắt tùy chỉnh để điều hướng cây thư mục
        vim.keymap.set("n", "<CR>", safe_open, opts("Open (Safe)"))
        vim.keymap.set("n", "o", safe_open, opts("Open (Safe)"))
        vim.keymap.set("n", "l", safe_open, opts("Open (Safe)"))
        vim.keymap.set("n", "<Right>", safe_open, opts("Open (Safe)"))
        vim.keymap.set("n", "h", safe_close_parent, opts("Close Directory (Safe)"))
        vim.keymap.set("n", "<Left>", safe_close_parent, opts("Close Directory (Safe)"))
      end

      require("nvim-tree").setup({
        on_attach = my_on_attach,
        -- Đồng bộ root của cây theo cwd (root.lua sẽ đổi cwd theo dự án),
        -- và tự cập nhật root/highlight theo file đang mở.
        sync_root_with_cwd = true,
        respect_buf_cwd = true,
        update_focused_file = {
          enable = true,
          update_root = {
            enable = false,
          },
        },
        sort = {
          sorter = "case_sensitive",
        },
        view = {
          width = 30,
        },
        renderer = {
          group_empty = true,
          root_folder_label = false, -- Ẩn dòng hiển thị thư mục gốc trên cùng (bớt 1 dòng chiều cao)
        },
        git = {
          enable = true,
        },
        filters = {
          git_ignored = true, -- Tự động ẩn các file/thư mục có trong .gitignore
          dotfiles = false, -- Hiển thị các file cấu hình bắt đầu bằng dấu chấm
          custom = { "^\\.git$" }, -- Ẩn thư mục .git
          exclude = { ".env", ".env.*" }, -- Giữ file .env hiển thị dù nằm trong .gitignore
        },
      })
    end,
  },
}
