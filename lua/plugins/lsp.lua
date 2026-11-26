return {
  -- Trình quản lý gói Mason
  {
    "williamboman/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog" },
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" } },
    opts = {
      ui = {
        border = "rounded",
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
    end,
  },

  -- Cấu hình LSP
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "Saghen/blink.cmp",
      "b0o/SchemaStore.nvim",
    },
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      { "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", desc = "Lsp Info" },
    },
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
            },
          },
        },
        jsonls = {
          settings = {
            json = {
              validate = { enable = true },
            },
          },
        },
        yamlls = {
          settings = {
            yaml = {
              schemaStore = {
                enable = false,
                url = "",
              },
            },
          },
        },
      },
      core_packages = {
        "lua-language-server",
        "stylua",
        { "json-lsp", bin = "npm" },
        { "yaml-language-server", bin = "npm" },
      },
      -- Khai báo tên binary tường minh cho server dùng cmd dạng hàm khi kiểm tra PATH ngoài Mason
      server_bins = {},
      mason_bundles = {},
    },
    config = function(_, opts)
      -- Lấy capabilities từ blink.cmp và áp dụng chung cho mọi LSP server
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      vim.lsp.config("*", { capabilities = capabilities })

      -- Nạp schema JSON/YAML trong config để tránh require SchemaStore lúc phân tích spec
      local has_schemastore, schemastore = pcall(require, "schemastore")
      if has_schemastore then
        if opts.servers.jsonls then
          opts.servers.jsonls = vim.tbl_deep_extend("force", opts.servers.jsonls, {
            settings = { json = { schemas = schemastore.json.schemas() } },
          })
        end
        if opts.servers.yamlls then
          opts.servers.yamlls = vim.tbl_deep_extend("force", opts.servers.yamlls, {
            settings = { yaml = { schemas = schemastore.yaml.schemas() } },
          })
        end
      end

      for server_name, server_opts in pairs(opts.servers or {}) do
        if type(server_opts) == "function" then
          server_opts = server_opts()
        end
        vim.lsp.config(server_name, server_opts)
      end

      -- Không tự động bật ts_ls và volar để nhường cho vtsls + vue_ls ở chế độ Hybrid
      require("mason-lspconfig").setup({
        ensure_installed = {},
        automatic_enable = {
          exclude = { "ts_ls", "volar" },
        },
      })

      -- Bật thêm các server đã có binary trong PATH hệ thống ngoài Mason
      for server_name in pairs(opts.servers or {}) do
        if not vim.lsp.is_enabled(server_name) then
          local cfg = vim.lsp.config[server_name]
          local bin = (opts.server_bins and opts.server_bins[server_name])
            or (cfg and type(cfg.cmd) == "table" and cfg.cmd[1] or nil)
          if bin and vim.fn.executable(bin) == 1 then
            vim.lsp.enable(server_name)
          end
        end
      end

      -- Tự động cài gói Mason cho core và từng ngôn ngữ khi mở đúng filetype
      local registry = require("mason-registry")
      local warned_missing_bins = {}

      local function install_mason_packages(pkg_specs, on_installed)
        if not pkg_specs or #pkg_specs == 0 then
          return
        end
        registry.refresh(vim.schedule_wrap(function()
          for _, spec in ipairs(pkg_specs) do
            local name = type(spec) == "table" and spec[1] or spec
            local bin = type(spec) == "table" and spec.bin or nil
            if bin and vim.fn.executable(bin) == 0 then
              local warn_key = bin .. ":" .. name
              if not warned_missing_bins[warn_key] then
                warned_missing_bins[warn_key] = true
                vim.notify(
                  string.format("Mason skipped '%s': required binary '%s' not found in PATH", name, bin),
                  vim.log.levels.WARN
                )
              end
            else
              local ok, pkg = pcall(registry.get_package, name)
              if ok and not pkg:is_installed() and not pkg:is_installing() then
                pkg:install(
                  {},
                  vim.schedule_wrap(function(success)
                    if success and on_installed then
                      on_installed(name)
                    end
                  end)
                )
              end
            end
          end
        end))
      end

      -- Bỏ qua tự động tải nền khi chạy headless (--headless) để không phát sinh tác vụ mạng ngoài ý muốn
      local is_headless = vim.fn.has("gui_running") == 0 and #vim.api.nvim_list_uis() == 0
      if not is_headless then
        install_mason_packages(opts.core_packages or {})
      end

      local mason_augroup = vim.api.nvim_create_augroup("MasonLanguageBundles", { clear = true })
      local triggered_bundles = {}
      local ft_to_bundle = {}

      local function trigger_bundle(bundle_name, bundle)
        if triggered_bundles[bundle_name] then
          return
        end
        triggered_bundles[bundle_name] = true
        if not is_headless then
          install_mason_packages(bundle.packages, bundle.on_installed)
        end
      end

      for bundle_name, bundle in pairs(opts.mason_bundles or {}) do
        for _, ft in ipairs(bundle.filetypes or {}) do
          ft_to_bundle[ft] = ft_to_bundle[ft] or {}
          table.insert(ft_to_bundle[ft], bundle_name)
        end
        if bundle.filetypes and #bundle.filetypes > 0 then
          vim.api.nvim_create_autocmd("FileType", {
            group = mason_augroup,
            pattern = bundle.filetypes,
            callback = function()
              trigger_bundle(bundle_name, bundle)
            end,
          })
        end
      end

      -- Kiểm tra các buffer đã nạp sẵn phòng trường hợp mở file trước khi lspconfig kích hoạt
      for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(bufnr) then
          local ft = vim.bo[bufnr].filetype
          for _, bundle_name in ipairs(ft_to_bundle[ft] or {}) do
            trigger_bundle(bundle_name, opts.mason_bundles[bundle_name])
          end
        end
      end

      -- Cấu hình icon & float cho Diagnostics
      vim.diagnostic.config({
        virtual_text = false,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
          },
        },
      })

      -- Phím tắt điều hướng Diagnostics toàn cục
      vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
      vim.keymap.set("n", "[d", function()
        vim.diagnostic.jump({ count = -1 })
      end, { desc = "Prev Diagnostic" })
      vim.keymap.set("n", "]d", function()
        vim.diagnostic.jump({ count = 1 })
      end, { desc = "Next Diagnostic" })

      -- Phím tắt LSP gắn theo buffer khi có LSP client kết nối
      local function goto_impl()
        require("fzf-lua").lsp_implementations({ jump1 = true })
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end

          map("gd", function()
            require("fzf-lua").lsp_definitions({ jump1 = true })
          end, "Go to Definition")
          map("gD", vim.lsp.buf.declaration, "Go to Declaration")
          map("gi", goto_impl, "Go to Implementation")
          map("gri", goto_impl, "Go to Implementation")
          map("grr", function()
            require("fzf-lua").lsp_references({ jump1 = true, ignore_current_line = true })
          end, "References")
          map("K", vim.lsp.buf.hover, "Hover Documentation")
          map("<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
        end,
      })
    end,
  },
}
