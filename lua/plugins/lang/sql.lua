-- Dùng chung parser sql cho các buffer mang filetype mysql;
-- gọi ở mức module để tránh xung đột nếu spec lang khác định nghĩa init cho nvim-treesitter
vim.treesitter.language.register("sql", "mysql")

-- Nhận diện buffer URI ảo (diffview://, fugitive://, scp://...) để không attach SQL LSP
local function is_virtual_uri(name)
  return name:match("^%a[%w+.-]*://") ~= nil
end

-- Tắt formatter mặc định của LSP để nhường toàn bộ định dạng SQL cho sqruff LSP
local function disable_lsp_formatting(client)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "sql" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Chỉ kích hoạt trên dự án PostgreSQL có file postgres-language-server.jsonc
        postgres_lsp = {
          root_markers = {},
          root_dir = function(bufnr, on_dir)
            local name = vim.api.nvim_buf_get_name(bufnr)
            if name == "" or is_virtual_uri(name) then
              return
            end
            local pg_root = vim.fs.root(name, { "postgres-language-server.jsonc" })
            if not pg_root then
              return
            end
            -- Nhường cho sqls nếu dự án con có file .sqls.yml nằm sâu hơn postgres-language-server.jsonc
            local sqls_root = vim.fs.root(name, { ".sqls.yml" })
            if sqls_root and #sqls_root > #pg_root then
              return
            end
            on_dir(pg_root)
          end,
          on_init = disable_lsp_formatting,
        },
        sqls = {
          -- Ghi đè root_markers mặc định (config.yml) để on_dir(nil) không fallback về file config.yml không liên quan
          root_markers = {},
          -- Nhường cho postgres_lsp trên buffer sql nếu dự án có postgres-language-server.jsonc cùng cấp hoặc gần hơn
          root_dir = function(bufnr, on_dir)
            local name = vim.api.nvim_buf_get_name(bufnr)
            if is_virtual_uri(name) then
              return
            end
            if name == "" then
              on_dir(nil)
              return
            end
            local sqls_root = vim.fs.root(name, { ".sqls.yml" })
            if vim.bo[bufnr].filetype ~= "mysql" then
              local pg_root = vim.fs.root(name, { "postgres-language-server.jsonc" })
              if pg_root and (not sqls_root or #pg_root >= #sqls_root) then
                return
              end
            end
            on_dir(sqls_root or vim.fs.root(name, { ".git" }))
          end,
          -- Tự truyền cờ -config nếu thư mục gốc dự án có file .sqls.yml; không có thì dùng ~/.config/sqls/config.yml
          cmd = function(dispatchers, config)
            local cmd = { "sqls" }
            if config.root_dir then
              local project_cfg = vim.fs.joinpath(config.root_dir, ".sqls.yml")
              if vim.uv.fs_stat(project_cfg) then
                cmd = { "sqls", "-config", project_cfg }
              end
            end
            return vim.lsp.rpc.start(cmd, dispatchers, {
              cwd = config.cmd_cwd or config.root_dir,
              env = config.cmd_env,
              detached = config.detached,
            })
          end,
          on_init = disable_lsp_formatting,
        },
        -- sqruff LSP đảm nhiệm cả lint diagnostics và format (đọc dialect/rules từ file .sqruff nếu có)
        sqruff = {
          filetypes = { "sql", "mysql" },
          root_markers = {},
          -- Bỏ qua buffer chưa có đường dẫn file (sqruff panic khi nhận đường dẫn rỗng) và URI ảo
          root_dir = function(bufnr, on_dir)
            local name = vim.api.nvim_buf_get_name(bufnr)
            if name == "" or is_virtual_uri(name) then
              return
            end
            on_dir(vim.fs.root(name, { ".sqruff", ".git" }) or vim.fs.dirname(name))
          end,
        },
      },
      server_bins = {
        sqls = "sqls",
      },
      mason_bundles = {
        sql = {
          filetypes = { "sql", "mysql" },
          packages = {
            "postgres-language-server",
            { "sqls", bin = "go" },
            "sqruff",
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      -- sqruff LSP cần hơn 500ms mặc định khi format file SQL trên ~100 dòng ngay sau khi sửa
      timeout_by_ft = {
        sql = 2000,
        mysql = 2000,
      },
    },
  },
}
