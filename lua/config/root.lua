local root_markers = {
  -- Cấp 1: Marker workspace / monorepo (ưu tiên cao nhất để giữ nguyên root cha)
  {
    "go.work",
    "pnpm-workspace.yaml",
    "turbo.json",
    "nx.json",
    "lerna.json",
  },
  -- Cấp 2: Marker dự án chính của từng ngôn ngữ
  {
    "composer.json",
    "artisan",
    "go.mod",
    "package.json",
    "deno.json",
    "pyproject.toml",
    "setup.py",
    "setup.cfg",
    "Cargo.toml",
  },
  -- Cấp 3: Marker build / cấu hình phụ
  {
    "requirements.txt",
    "Pipfile",
    "CMakeLists.txt",
    "compile_commands.json",
    "Makefile",
    "configure.ac",
    "meson.build",
  },
  -- Cấp 4: Fallback theo Git repository
  ".git",
}

local goroot = vim.env.GOROOT
local gomodcache = vim.env.GOMODCACHE
local go_env_checked = false

-- Lấy GOROOT và GOMODCACHE để tránh đổi CWD vào thư viện Go khi dùng gd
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

    -- Bỏ qua URI ảo, thư mục cache thư viện ngoài và node_modules để giữ nguyên CWD dự án
    if
      path:match("^%a+://")
      or path:match("[/\\]%.cargo[/\\]")
      or path:match("[/\\]go[/\\]pkg[/\\]mod[/\\]")
      or is_go_runtime_path(path)
      or path:match("[/\\]node_modules[/\\]")
    then
      return
    end

    -- Xử lý riêng thư mục vendor/ (PHP Composer hoặc Go vendor): giữ root ở thư mục dự án chứa composer.json/go.mod
    -- Không bỏ qua mù quáng mọi đường dẫn chứa "vendor" để tránh gãy dự án nằm trong đường dẫn như ~/src/vendor/my-app
    local cwd = vim.fn.getcwd():gsub("[/\\]+$", "")
    if vim.startswith(path, cwd .. "/vendor/") then
      return
    end

    local pos = 1
    while true do
      local s, e = path:find("[/\\]vendor[/\\]", pos)
      if not s then
        break
      end
      local before_vendor = path:sub(1, s - 1)
      if
        before_vendor ~= ""
        and (vim.uv.fs_stat(before_vendor .. "/composer.json") or vim.uv.fs_stat(before_vendor .. "/go.mod"))
      then
        local project_root = vim.fs.root(before_vendor, root_markers) or before_vendor
        vim.b[ctx.buf].project_root = project_root
        vim.b[ctx.buf].project_root_path = path
        vim.g.last_project_root = project_root
        if project_root ~= vim.fn.getcwd() then
          pcall(vim.fn.chdir, project_root)
        end
        return
      end
      pos = e
    end

    -- Dùng cache theo buffer nếu đường dẫn không đổi; ngược lại tính lại qua vim.fs.root
    local root
    if vim.b[ctx.buf].project_root_path == path and vim.b[ctx.buf].project_root then
      root = vim.b[ctx.buf].project_root
    else
      root = vim.fs.root(ctx.buf, root_markers)
      if root and root ~= "" then
        vim.b[ctx.buf].project_root = root
        vim.b[ctx.buf].project_root_path = path
      end
    end

    if root and root ~= "" then
      vim.g.last_project_root = root
      if root ~= vim.fn.getcwd() then
        pcall(vim.fn.chdir, root)
      end
    end
  end,
})
