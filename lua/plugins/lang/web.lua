-- Tạo cấu hình vtsls kèm plugin TypeScript của Vue khi vue-language-server đã có trong Mason
local function build_vtsls_config()
  local vue_ts_path = vim.fn.stdpath("data") .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
  local global_plugins = {}
  if vim.uv.fs_stat(vue_ts_path) then
    table.insert(global_plugins, {
      name = "@vue/typescript-plugin",
      location = vue_ts_path,
      languages = { "vue" },
      configNamespace = "typescript",
    })
  end

  return {
    filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
    settings = {
      vtsls = {
        tsserver = {
          globalPlugins = global_plugins,
        },
      },
    },
  }
end

return {
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "blade", "php", "markdown" },
    opts = {},
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "javascript", "typescript", "tsx", "jsdoc", "vue", "scss" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = build_vtsls_config,
        vue_ls = {},
        eslint = {},
        tailwindcss = {},
      },
      mason_bundles = {
        web = {
          filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "html", "css", "scss" },
          packages = {
            { "vtsls", bin = "npm" },
            { "vue-language-server", bin = "npm" },
            { "eslint-lsp", bin = "npm" },
            { "tailwindcss-language-server", bin = "npm" },
            { "prettierd", bin = "npm" },
          },
          -- Nạp lại vtsls sau khi vue-language-server cài xong để kích hoạt @vue/typescript-plugin
          on_installed = function(pkg_name)
            if pkg_name == "vue-language-server" then
              vim.lsp.config("vtsls", build_vtsls_config())
              for _, client in ipairs(vim.lsp.get_clients({ name = "vtsls" })) do
                client:stop()
              end
              vim.schedule(function()
                vim.cmd.doautoall("nvim.lsp.enable FileType")
              end)
            end
          end,
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        vue = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        scss = { "prettierd", "prettier", stop_after_first = true },
      },
    },
  },
}
