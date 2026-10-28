local root_markers = {
  -- Cấp 1: Marker dự án chính của các ngôn ngữ
  {
    "composer.json",
    "artisan",
    "go.mod",
    "go.work",
    "package.json",
    "deno.json",
    "pyproject.toml",
    "setup.py",
    "setup.cfg",
    "Cargo.toml",
  },
  -- Cấp 2: Marker build / cấu hình phụ
  {
    "requirements.txt",
    "Pipfile",
    "CMakeLists.txt",
    "compile_commands.json",
    "Makefile",
    "configure.ac",
    "meson.build",
  },
  -- Cấp 3: Fallback theo Git repository
  ".git",
}

local goroot = vim.env.GOROOT
local gomodcache = vim.env.GOMODCACHE
local go_env_checked = false

-- Lấy GOROOT và GOMODCACHE để tránh đổi cwd vào thư viện Go khi dùng gd
local function get_go_paths()
  if go_env_checked then
    return goroot, gomodcache
  end
  go_env_checked = true
  if not (goroot and gomodcache) and vim.fn.executable("go") == 1 then
    local out = vim.fn.systemlist({ "go", "env", "GOROOT", "GOMODCACHE" })
    if vim.v.shell_error == 0 and #out >= 2 then
      goroot = (out[1] and out[1] ~= "") and out[1] or goroot
      gomodcache = (out[2] and out[2] ~= "") and out[2] or gomodcache
    end
  end
  goroot = goroot and goroot:gsub("[/\\]+$", "") or nil
  gomodcache = gomodcache and gomodcache:gsub("[/\\]+$", "") or nil
  return goroot, gomodcache
end

local function is_go_runtime_path(path)
  local g_root, g_modcache = get_go_paths()
  return (g_root ~= nil and vim.startswith(path, g_root .. "/"))
    or (g_modcache ~= nil and vim.startswith(path, g_modcache .. "/"))
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufReadPost" }, {
  group = vim.api.nvim_create_augroup("NativeProjectRoot", { clear = true }),
  callback = function(ctx)
    local path = vim.api.nvim_buf_get_name(ctx.buf)
    if path == "" or vim.bo[ctx.buf].buftype ~= "" then
      return
    end

    -- Bỏ qua nhanh URI ảo, cache cargo và đường dẫn go/pkg/mod mặc định
    if path:match("^%a+://") or path:match("[/\\]%.cargo[/\\]") or path:match("[/\\]go[/\\]pkg[/\\]mod[/\\]") then
      return
    end

    local root = vim.fs.root(ctx.buf, root_markers)
    if root and root ~= "" and root ~= vim.fn.getcwd() and not is_go_runtime_path(path) then
      pcall(vim.fn.chdir, root)
    end
  end,
})
