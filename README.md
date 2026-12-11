# Neovim Configuration (v0.12+)

Cấu hình Neovim cá nhân dùng Native LSP API với 5 workflow chính (`C/C++`, `Go`, `PHP`, `Web` JS/React/Vue, `SQL`):
* **Giao diện**: Catppuccin Mocha, cấu hình diagnostics inline, statusline (`lualine.nvim`) và bufferline (`bufferline.nvim`).
* **LSP & Autocomplete**: Native LSP (`vim.lsp.config`, `vim.lsp.enable`) kết hợp `blink.cmp` (engine completion viết bằng Rust) và `SchemaStore.nvim` cho JSON/YAML.
* **Bộ gõ Fcitx5**: Tự động tắt bộ gõ tiếng Việt khi thoát Insert mode (`<Esc>`), lưu và khôi phục trạng thái theo từng buffer.
* **Tìm kiếm & Motion**: `fzf-lua`, `grug-far` (tìm và thay thế toàn dự án), `flash.nvim` (nhảy theo nhãn ký tự).

---

## Yêu cầu hệ thống (Prerequisites)

| Package | Bắt buộc | Dùng cho |
| :--- | :--- | :--- |
| [Neovim](https://github.com/neovim/neovim) >= 0.11 (khuyến nghị 0.12+) | Có | Native LSP API (`vim.lsp.config`, `vim.lsp.enable`) |
| [Git](https://github.com/git/git) | Có | Bootstrap `lazy.nvim`, tải plugin, `gitsigns`, `diffview` |
| [ripgrep (`rg`)](https://github.com/BurntSushi/ripgrep) | Có | Live grep của `fzf-lua`, backend tìm kiếm của `grug-far` |
| [fzf](https://github.com/junegunn/fzf) | Có | Binary fuzzy finder mà `fzf-lua` gọi tới |
| [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) + C compiler (`gcc`/`clang`) | Có | `nvim-treesitter` (nhánh `main`) biên dịch parser khi cài |
| `curl`, `tar`, `unzip`, `gzip` | Có | Mason tải công cụ; `blink.cmp` tải binary Rust dựng sẵn |
| [Node.js](https://github.com/nodejs/node) + `npm` | Có (cho JSON/YAML, Web, PHP LSP) | Mason cài `json-lsp`, `yaml-language-server`, `vtsls`, `vue-language-server`, `eslint-lsp`, `tailwindcss-language-server`, `prettierd`, `intelephense`, `blade-formatter`, chạy `php-debug-adapter` |
| [Go](https://github.com/golang/go) | Có (cho Go workflow và `sqls`) | Mason cài `gopls`, `delve`, `goimports`, `gofumpt`, `sqls` |
| [PHP](https://www.php.net/) + [Composer](https://getcomposer.org/) | Không (chỉ khi dùng PHP tooling) | `pint` yêu cầu `composer`; `php-cs-fixer` và `phpstan` yêu cầu `php` |
| [Clang](https://clangd.llvm.org/) (`clangd`, `clang-format`) + [GDB](https://sourceware.org/gdb/) >= 14 | Không (chỉ khi dùng C/C++) | `clangd` và `clang-format` ưu tiên dùng binary có sẵn trong `PATH` (nếu thiếu sẽ cài qua Mason); `gdb >= 14` cung cấp native DAP (`--interpreter=dap`) |
| [Nerd Font](https://github.com/ryanoasis/nerd-fonts) | Có | Icon của `nvim-web-devicons`, `blink.cmp`, statusline, bufferline |
| [fd](https://github.com/sharkdp/fd) | Không | `fzf-lua` ưu tiên `fd` để liệt kê file; không có thì dùng `rg` |
| [Fcitx5](https://github.com/fcitx/fcitx5) (`fcitx5-remote`) | Không | Tự chuyển bộ gõ khi thoát Insert mode (Linux); không có thì module bỏ qua |
| [LazyGit](https://github.com/jesseduffield/lazygit) | Không | `<leader>gg` |
| [ImageMagick](https://github.com/ImageMagick/ImageMagick) + terminal hỗ trợ Kitty graphics protocol ([Kitty](https://github.com/kovidgoyal/kitty), [WezTerm](https://github.com/wez/wezterm), [Ghostty](https://github.com/ghostty-org/ghostty)) | Không | `image.nvim` hiển thị ảnh trong Markdown |
| Clipboard provider: [win32yank](https://github.com/equalsraf/win32yank) (WSL), [wl-clipboard](https://github.com/bugaevc/wl-clipboard) (Wayland) hoặc [xclip](https://github.com/astrand/xclip) (X11) | Không | `clipboard = "unnamedplus"` dùng chung clipboard với hệ thống |

Kiểm tra sau khi cài: `:checkhealth`.

---

## Cài đặt (Installation)

```bash
# 1. Sao lưu cấu hình cũ (nếu có)
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak

# 2. Clone repository vào thư mục config
git clone https://github.com/haminh7036/neovim-config.git ~/.config/nvim

# 3. Khởi động Neovim (lazy.nvim tự tải plugin; Mason tự cài nhóm công cụ core)
nvim
```

Không cần chạy `MasonInstall` thủ công:
* Khi khởi động LSP lần đầu, Mason tự cài nhóm công cụ core (`lua-language-server`, `stylua`, `json-lsp`, `yaml-language-server`).
* Lần đầu mở file thuộc `C/C++` (`c`/`cpp`/`objc`/`objcpp`), `Go`, `PHP`/`Blade`, `Web` (`JS`/`TS`/`JSX`/`TSX`/`Vue`/`HTML`/`CSS`/`SCSS`) hoặc `SQL` (`sql`/`mysql`), Mason tự cài gói công cụ của ngôn ngữ đó nếu binary nền tảng (`go`, `npm`, `php`, `composer`) đã có trong `PATH` (nếu thiếu sẽ hiện cảnh báo một lần và bỏ qua gói phụ thuộc); riêng `clangd` và `clang-format` chỉ được cài qua Mason khi chưa có sẵn trong `PATH`.

---

## Cấu trúc thư mục (Directory Structure)

```text
~/.config/nvim/
├── init.lua                # Điểm khởi đầu nạp cấu hình
├── lazy-lock.json          # Khóa phiên bản các plugin
├── docs/                   # Tài liệu chi tiết
│   ├── keymaps.md          # Danh sách phím tắt và hướng dẫn snippet
│   └── behaviors.md        # Cơ chế hoạt động ngầm
└── lua/
    ├── config/
    │   ├── autocmds.lua    # Tự động reload file, highlight yank, auto-save...
    │   ├── fcitx5.lua      # Quản lý trạng thái Fcitx5/Fcitx theo buffer qua fcitx5-remote
    │   ├── keymaps.lua     # Phím tắt chung, điều hướng cửa sổ
    │   ├── lazy.lua        # Khởi tạo lazy.nvim và import plugins + plugins.lang
    │   ├── options.lua     # Thiết lập Vim options (tab, indent, line number...)
    │   └── root.lua        # Nhận diện thư mục gốc dự án và đổi CWD
    └── plugins/            # Cấu hình plugin dùng chung (LSP, UI, Git, Motion...)
        └── lang/           # Cấu hình bổ sung theo từng ngôn ngữ
            ├── c.lua       # Treesitter, clangd, clang-format, GDB DAP
            ├── go.lua      # Treesitter, gopls, goimports/gofumpt, golangci-lint, delve
            ├── php.lua     # Treesitter, intelephense, pint/php-cs-fixer/blade-formatter, phpstan, Xdebug
            ├── sql.lua     # Treesitter, postgres_lsp, sqls, sqruff LSP (lint + format)
            └── web.lua     # Treesitter, nvim-ts-autotag, vtsls + vue_ls (Hybrid), eslint, tailwindcss, prettierd
```

---

## Tính năng chính

1. **Bộ gõ Fcitx5**:
   - Gọi `fcitx5-remote` (hoặc `fcitx-remote`) đồng bộ qua mảng tham số, không mở shell con.
   - Chuyển về tiếng Anh khi thoát Insert mode (`InsertLeavePre`), khôi phục trạng thái riêng của từng buffer khi quay lại Insert mode (`InsertEnter`, `BufEnter`) hoặc chuyển cửa sổ hệ điều hành (`FocusGained`, `FocusLost`, `VimLeavePre`).
   - Giữ trạng thái tiếng Anh trên các buffer tiện ích (`NvimTree`, `fzf`, `lazy`, `mason`, `checkhealth`, `help`, `terminal`, `nofile`, `quickfix`, `prompt`).

2. **Native LSP, Completion & Mason Bootstrap**:
   - Sử dụng Native LSP API (`vim.lsp.config`, `vim.lsp.enable`) cùng `mason.nvim` và `mason-lspconfig.nvim`.
   - `blink.cmp`: Engine completion viết bằng Rust, bật Signature Help khi nhập tham số hàm và tích hợp provider `lazydev` cho Neovim Lua API.
   - `tiny-inline-diagnostic`: Hiển thị thông báo lỗi cuối dòng khi có LSP attach.
   - `fidget.nvim`: Hiển thị tiến trình LSP ở góc màn hình.
   - Điều hướng LSP (`gd`, `gD`, `gi`/`gri`, `grr`, `K`, `<leader>cr`, `<leader>ca`) gắn theo từng buffer qua `LspAttach`, mở danh sách definition/implementation/reference qua `fzf-lua`.
   - `nvim-treesitter` (nhánh `main`): Cài đặt parser và kích hoạt highlight, indentexpr qua autocmd `FileType`.
   - `nvim-treesitter-context`: Ghim tối đa 3 dòng ngữ cảnh khai báo (`function`, `if`, `for`, `class`...) ở đầu cửa sổ.
   - `root.lua`: Nhận diện thư mục gốc dự án theo 4 tầng marker (Workspace/monorepo -> Language root -> Build/config -> `.git`), bỏ qua URI ảo, `.cargo`, `go/pkg/mod`, `GOROOT`/`GOMODCACHE`, `node_modules` và xử lý riêng thư mục `vendor/`.

3. **5 Workflow Ngôn ngữ**:
   - **C/C++ (`lua/plugins/lang/c.lua`)**: parser `c`/`cpp`/`make`, `clangd` (`--background-index`, `--clang-tidy`, `--header-insertion=iwyu`, `--completion-style=detailed`, `--fallback-style=llvm`), format bằng `clang-format`, debug qua native DAP của GDB (`--interpreter=dap`: Launch, Launch with arguments, Select and attach to process).
   - **Go (`lua/plugins/lang/go.lua`)**: `gopls` (`staticcheck`, `shadow`, Inlay Hints, `usePlaceholders`), format bằng `goimports` + `gofumpt`, lint bằng `golangci-lint`, debug với `nvim-dap-go` + `delve`.
   - **PHP & Laravel Blade (`lua/plugins/lang/php.lua`)**: `intelephense` (tắt telemetry), parser `php`/`php_only`/`phpdoc`/`blade`, comment Blade qua `ts-comments.nvim` (`{{-- %s --}}`), format bằng `pint` (fallback `php_cs_fixer`) và `blade-formatter`, lint bằng `phpstan` (`--memory-limit=2G`), debug Xdebug cổng `9003` (Local và Docker `/var/www/html`).
   - **SQL (`lua/plugins/lang/sql.lua`)**: parser `sql` (dùng chung cho cả filetype `sql` và `mysql`), `postgres_lsp` cho dự án PostgreSQL có file `postgres-language-server.jsonc` (completion, hover, typecheck, lint migration), `sqls` cho các dự án SQL khác như MySQL/SQLite (tự nhận `.sqls.yml` ở thư mục gốc dự án qua cờ `-config`, nếu không có sẽ dùng `~/.config/sqls/config.yml`, và tự bỏ qua attach trên buffer `sql` khi dự án dùng `postgres_lsp`), `sqruff` LSP cho lint diagnostics và format (đọc dialect và rule từ `.sqruff` nếu có).
   - **Web JS/React/Vue (`lua/plugins/lang/web.lua`)**: `vtsls` kết hợp `vue_ls` ở chế độ Hybrid (`@vue/typescript-plugin`, tự loại trừ `ts_ls` và `volar` khỏi `automatic_enable`), `eslint`, `tailwindcss`, format bằng `prettierd`/`prettier`, tự đóng/đổi thẻ HTML/JSX/Vue/Blade qua `nvim-ts-autotag`.

4. **Giao diện & Điều hướng**:
   - `catppuccin`: Đặt colorscheme `catppuccin-mocha` và màu `FlashLabel`.
   - `lualine.nvim`: Thanh trạng thái toàn cục (`laststatus = 3`), hiển thị đường dẫn tương đối (`path = 1`) để phân biệt các file trùng tên.
   - `bufferline.nvim`: Tab buffer đánh số thứ tự (`ordinal`), hiển thị số lượng lỗi LSP và chừa khoảng trống cho `NvimTree`.
   - `indent-blankline.nvim`: Đường kẻ thụt lề (`│`) và đánh dấu khối code chứa con trỏ.
   - `neoscroll.nvim`: Cuộn màn hình theo hàm easing bậc hai; `<C-u>`/`<C-d>` tự căn giữa (`zz`) sau khi cuộn.
   - `nvim-tree.lua`: Cây thư mục đồng bộ với `cwd` từ `root.lua`, chặn thao tác lùi ra khỏi thư mục gốc dự án, hiện dotfiles nhưng ẩn `.git` và giữ `.env` hiển thị.
   - `which-key.nvim`: Popup gợi ý phím tắt theo nhóm Leader và mở trực tiếp buffer theo số thứ tự qua `<leader>b1..9`.

5. **Git, Diagnostics, Tìm kiếm & Session**:
   - **Git**: `gitsigns.nvim` (hunk signs, stage/reset/preview hunk, blame dòng, diff), `git-conflict.nvim` (chọn ours/theirs/both/none, tự tắt diagnostic khi có conflict), `diffview.nvim` (diff toàn dự án và lịch sử file) và `Snacks.lazygit`.
   - **Diagnostics & TODO**: `trouble.nvim` (panel diagnostics, symbols, quickfix, loclist) và `todo-comments.nvim` (highlight và tìm TODO/FIX/NOTE).
   - **Tìm kiếm & Chỉnh sửa**: `fzf-lua`, `grug-far.nvim` (tìm và thay thế theo dự án/file), `flash.nvim`, `mini.ai`, `nvim-surround`, `nvim-autopairs`, `guess-indent.nvim`, `ts-comments.nvim`, `dial.nvim`.
   - **Session & Dashboard**: `persistence.nvim` (lưu session theo `last_project_root`, tự đóng `nvim-tree` trước khi lưu) và `snacks.nvim` (dashboard mở đầu, floating terminal).

---

## Phím tắt thường dùng (Core Keymaps)

Danh sách phím tắt đầy đủ và hướng dẫn dùng Snippet/Placeholder xem tại [docs/keymaps.md](docs/keymaps.md); cơ chế chạy ngầm xem tại [docs/behaviors.md](docs/behaviors.md).

| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Ctrl + s` | Lưu file hiện tại và về Normal mode | Normal / Insert / Visual |
| `Space + Space` | Tìm kiếm file trong thư mục làm việc (`fzf-lua`) | Normal |
| `Space + /` | Tìm kiếm nội dung văn bản (Live Grep) trong dự án | Normal |
| `Space + e` | Bật / tắt File Explorer (`nvim-tree`) | Normal |
| `Space + ,` | Chuyển đổi buffer qua FZF | Normal |
| `Shift + l` / `Shift + h` | Chuyển sang buffer kế tiếp / trước đó | Normal |
| `Ctrl + h / j / k / l` | Di chuyển focus sang cửa sổ Trái / Dưới / Trên / Phải | Normal |
| `Ctrl + /` | Bật / tắt Floating Terminal | Normal / Terminal |
| `gd` / `grr` | Nhảy đến định nghĩa / Liệt kê tham chiếu LSP | Normal |
| `K` | Xem tài liệu hover của symbol dưới con trỏ | Normal |
| `Space + ca` | Danh sách code action tại con trỏ | Normal |
| `Space + cr` | Đổi tên symbol trên toàn workspace (Rename) | Normal |
| `Space + cf` | Format mã nguồn file hiện tại | Normal / Visual |
| `<Tab>` / `<S-Tab>` | Chọn gợi ý tiếp theo / trước đó, hoặc nhảy qua các placeholder trong snippet | Insert / Select |
| `<CR>` (Enter) | Chấp nhận mục gợi ý completion | Insert |
| `Space + gg` | Mở LazyGit | Normal |
| `s` + 2 ký tự | Nhảy đến vị trí đích trên màn hình (`flash.nvim`) | Normal / Visual / Operator |
| `Space + ?` | Mở bảng tra cứu toàn bộ phím tắt (`which-key`) | Normal |
