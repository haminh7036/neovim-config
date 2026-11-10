# Neovim Configuration (v0.12+)

Cấu hình Neovim cá nhân, dùng Native LSP API và Go tooling:
* **Giao diện**: Catppuccin Mocha, chỉnh độ tương phản cho code, LSP diagnostics và nhãn `flash.nvim`.
* **LSP & Autocomplete**: Native LSP (Neovim 0.12+) kết hợp `blink.cmp` (engine gợi ý code viết bằng Rust).
* **Bộ gõ Fcitx5**: Tự động chuyển về tiếng Anh khi thoát Insert mode (`<Esc>`), ghi nhớ trạng thái theo từng buffer.
* **Tìm kiếm & Motion**: `fzf-lua`, `grug-far` (tìm/thay thế toàn dự án), `flash.nvim` (nhảy đến vị trí bằng nhãn ký tự).

---

## Yêu cầu hệ thống (Prerequisites)

| Package | Bắt buộc | Dùng cho |
| :--- | :--- | :--- |
| [Neovim](https://github.com/neovim/neovim) >= 0.11 (khuyến nghị 0.12+) | Có | Native LSP API (`vim.lsp.config`, `vim.lsp.enable`) |
| [Git](https://github.com/git/git) | Có | Bootstrap `lazy.nvim`, tải plugin, `gitsigns`, `diffview` |
| [ripgrep (`rg`)](https://github.com/BurntSushi/ripgrep) | Có | Live grep của `fzf-lua`, backend tìm kiếm của `grug-far` |
| [fzf](https://github.com/junegunn/fzf) | Có | Binary fuzzy finder mà `fzf-lua` gọi tới |
| [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) + C compiler (`gcc`/`clang`) | Có | `nvim-treesitter` (nhánh `main`) biên dịch parser khi cài |
| `curl`, `tar`, `unzip`, `gzip` | Có | Mason tải LSP/tool; `blink.cmp` tải binary Rust dựng sẵn |
| [Go](https://github.com/golang/go) | Có (cho Go tooling) | Mason cài `gopls`, `delve`, `goimports`, `gofumpt` qua `go install` |
| [Node.js](https://github.com/nodejs/node) + npm | Có (cho JSON/YAML LSP) | Mason cài `jsonls`, `yamlls` qua npm |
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

# 3. Khởi động Neovim (lazy.nvim sẽ tự động cài đặt plugin)
nvim

# 4. Cài đặt toàn bộ công cụ Go (LSP, formatter, linter, debugger) qua Mason
#    Chạy 1 lần trên mỗi máy (binary không lưu trong git, chỉ cấu hình được đồng bộ).
nvim --headless -c "MasonInstall gopls delve golangci-lint goimports gofumpt" -c "qa"
```

---

## Cấu trúc thư mục (Directory Structure)

```text
~/.config/nvim/
├── init.lua            # Điểm khởi đầu nạp cấu hình
├── lazy-lock.json      # Quản lý phiên bản plugin
├── docs/               # Tài liệu chi tiết
│   ├── keymaps.md      # Danh sách phím tắt và hướng dẫn snippet
│   └── behaviors.md    # Cơ chế hoạt động ngầm
└── lua/
    ├── config/
    │   ├── autocmds.lua # Tự động reload file, highlight yank, auto-save...
    │   ├── fcitx5.lua   # Điều khiển Fcitx5 qua Libuv
    │   ├── keymaps.lua  # Phím tắt chung, điều hướng cửa sổ
    │   ├── lazy.lua     # Khởi tạo và thiết lập lazy.nvim
    │   ├── options.lua  # Thiết lập Vim options (tab, indent, line number...)
    │   └── root.lua     # Tự động nhận diện thư mục gốc dự án
    └── plugins/         # Cấu hình từng plugin riêng biệt (LSP, UI, Git, Motion...)
```

---

## Tính năng chính

1. **Bộ gõ Fcitx5**:
   - Tự động chuyển về tiếng Anh khi thoát Insert mode, khôi phục lại tiếng Việt khi gõ tiếp.
   - Nhớ trạng thái IME độc lập cho từng buffer; tự tắt IME trên các cửa sổ tiện ích (`NvimTree`, `fzf`, `lazy`).

2. **Native LSP & Completion**:
   - Sử dụng Native LSP API của Neovim 0.12+.
   - `blink.cmp`: Engine gợi ý code viết bằng Rust, bật Signature Help khi nhập tham số hàm và tích hợp provider `lazydev` cho Neovim Lua API.
   - `tiny-inline-diagnostic`: Hiển thị thông báo lỗi cuối dòng, không thay đổi vị trí các dòng/cột khác.
   - `fidget.nvim`: Hiển thị tiến trình LSP (loading, indexing...) ở góc màn hình thay vì lẫn vào `:messages`.
   - Quản lý LSP server, linter và formatter tập trung qua `mason.nvim`.
   - `gopls` nạp cấu hình phân tích tĩnh (`staticcheck`, `shadow`), Inlay Hints (kiểu biến, tên tham số) và placeholder.
   - Điều hướng (`gd`, `gi`, `grr`, `gri`) qua `fzf-lua`: có preview code khi nhiều kết quả, thay vì quickfix list tĩnh.
   - `nvim-treesitter` (nhánh `main`): Tự động tải parser và kích hoạt highlight, indentexpr qua autocmd `FileType`.
   - `root.lua`: Nhận diện thư mục gốc dự án theo 3 tầng marker (Primary -> Secondary -> Fallback `.git`), bỏ qua `GOMODCACHE`, `GOROOT` và `.cargo` để giữ nguyên CWD khi điều hướng vào thư viện ngoài.
   - `nvim-treesitter-context`: Ghim dòng khai báo function/if/for/class... ở đầu cửa sổ khi cuộn xuống sâu bên trong, giới hạn tối đa 3 dòng.

3. **Giao diện Catppuccin Mocha**:
   - Bảng màu dark, áp dụng đồng bộ cho các plugin (statusline, bufferline, diagnostics...).
   - `indent-blankline.nvim`: Hiển thị đường kẻ thụt lề (`│`) và đánh dấu phạm vi (scope) của khối mã nguồn hiện tại.
   - `neoscroll.nvim`: Hiệu ứng cuộn màn hình cho các phím `<C-u>`, `<C-d>`, `zt`, `zz`, `zb`.
   - Nhãn `flash.nvim` dùng màu tương phản cao so với nền.

4. **Tìm kiếm & Chỉnh sửa**:
   - **Tìm kiếm**: `fzf-lua` tìm file và grep bằng fuzzy finder; `grug-far` tìm & thay thế trên toàn dự án.
   - **Tự động lưu & đồng bộ**: Tự động lưu file khi chuyển buffer; tự reload khi file thay đổi từ bên ngoài (git pull, switch branch).
   - **Text Objects & Surround**: `mini.ai` mở rộng thao tác hàm/tham số; `nvim-surround` thêm, đổi, xóa dấu ngoặc; `nvim-autopairs` tự động đóng cặp ngoặc và dấu nháy khi gõ.
   - **Thụt lề tự động**: `guess-indent.nvim` tự nhận diện tab/space và độ rộng theo từng file khi mở, tránh lệch convention giữa các dự án (Go dùng tab, PHP dùng 4-space...).
   - **Comment theo ngữ cảnh**: `ts-comments.nvim` xác định `commentstring` dựa trên vùng Treesitter chứa con trỏ, không theo filetype cố định của cả file; comment đúng cú pháp trong ngôn ngữ nhúng (vd. JS trong `<script>` của HTML).

5. **Debug (DAP) & Go Tooling**:
   - **`nvim-dap`** + **`nvim-dap-ui`**: Step debugger (breakpoint, step over/into/out, inspect biến, REPL).
   - **`nvim-dap-go`**: Tự cấu hình adapter Delve (`dlv`) cho Go, kèm lệnh debug 1 test case (`debug_test`/`debug_last_test`).
   - **`nvim-lint`**: Lint chạy nền không chặn giao diện (non-blocking), dùng `golangci-lint` cho Go (bắt lỗi sâu hơn `go vet`: `errcheck`, `staticcheck`, `gosec`...).
   - **`conform.nvim`**: Format khi lưu file, Go dùng `goimports` (tự fix import) + `gofumpt` (format chặt hơn `gofmt` chuẩn).
   - Toàn bộ binary (`dlv`, `golangci-lint`, `goimports`, `gofumpt`, `gopls`) đều quản lý tập trung qua `mason.nvim`, không cần `go install` thủ công.

6. **Dashboard**:
   - `snacks.nvim`: Bật module `dashboard` (màn hình chào khi mở Neovim ở thư mục, không chỉ định file); dùng `Snacks.lazygit` (`<leader>gg`, bấm `e` trong lazygit mở file ở Neovim hiện tại, theme lazygit theo colorscheme) và `Snacks.terminal` (floating terminal, tự co giãn khi resize).

---

## Phím tắt thường dùng (Core Keymaps)

Bảng tổng hợp các thao tác cốt lõi trong quá trình làm việc. Toàn bộ danh sách phím tắt chi tiết và hướng dẫn sử dụng Snippet/Placeholder xem tại [docs/keymaps.md](docs/keymaps.md); các cơ chế hoạt động ngầm (tự động lưu, quản lý bộ gõ, dán đè, thụt lề...) xem tại [docs/behaviors.md](docs/behaviors.md).

| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Ctrl + s` | Lưu file hiện tại | Normal / Insert / Visual |
| `Space + Space` | Tìm kiếm file trong toàn dự án (`fzf-lua`) | Normal |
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
| `Space + cf` | Format mã nguồn file hiện tại | Normal |
| `<Tab>` / `<S-Tab>` | Chọn gợi ý tiếp theo / trước đó, hoặc nhảy qua các placeholder trong snippet | Insert / Select |
| `<CR>` (Enter) | Chấp nhận mục gợi ý completion | Insert |
| `Space + gg` | Mở LazyGit | Normal |
| `s` + 2 ký tự | Nhảy trực tiếp đến vị trí đích trên màn hình (`flash.nvim`) | Normal / Visual |
| `Space + ?` | Mở bảng tra cứu toàn bộ phím tắt (`which-key`) | Normal |
