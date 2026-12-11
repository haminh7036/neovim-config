-- Chỉ cài clangd và clang-format qua Mason khi chưa có sẵn trong PATH hệ thống
local function build_mason_packages()
  local packages = {}
  if vim.fn.executable("clangd") == 0 then
    table.insert(packages, "clangd")
  end
  if vim.fn.executable("clang-format") == 0 then
    table.insert(packages, "clang-format")
  end
  return packages
end

-- Nhắc nhập đường dẫn file thực thi cho các cấu hình debug GDB
local function prompt_program()
  return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
end

-- Tạo bản sao cấu hình GDB DAP dùng chung cho C và C++
local function build_dap_configs()
  return {
    {
      name = "Launch",
      type = "gdb",
      request = "launch",
      program = prompt_program,
      cwd = "${workspaceFolder}",
      stopAtBeginningOfMainSubprogram = false,
    },
    {
      name = "Launch with arguments",
      type = "gdb",
      request = "launch",
      program = prompt_program,
      args = function()
        return vim.split(vim.fn.input("Arguments: "), " +", { trimempty = true })
      end,
      cwd = "${workspaceFolder}",
      stopAtBeginningOfMainSubprogram = false,
    },
    {
      name = "Select and attach to process",
      type = "gdb",
      request = "attach",
      program = prompt_program,
      pid = function()
        local name = vim.fn.input("Executable name (filter): ")
        return require("dap.utils").pick_process({ filter = name })
      end,
      cwd = "${workspaceFolder}",
    },
  }
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "c", "cpp", "make" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--fallback-style=llvm",
          },
        },
      },
      mason_bundles = {
        c = {
          filetypes = { "c", "cpp", "objc", "objcpp" },
          packages = build_mason_packages(),
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
      },
    },
  },
  {
    "mfussenegger/nvim-dap",
    opts = {
      adapters = {
        -- Sử dụng native DAP adapter tích hợp sẵn từ GDB 14+
        gdb = {
          type = "executable",
          command = "gdb",
          args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
        },
      },
      configurations = {
        c = build_dap_configs(),
        cpp = build_dap_configs(),
      },
    },
  },
}
