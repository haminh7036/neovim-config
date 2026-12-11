# Danh sách phím tắt (Keymaps Guide)

Tài liệu liệt kê toàn bộ phím tắt và cơ chế điều khiển trong cấu hình Neovim.

---

## Mục lục
1. [Điều hướng cửa sổ & Thao tác chung](#1-điều-hướng-cửa-sổ--thao-tác-chung)
2. [Quản lý Buffer](#2-quản-lý-buffer)
3. [Tìm kiếm & Thay thế (FZF-Lua, Grug-Far & Flash)](#3-tìm-kiếm--thay-thế-fzf-lua-grug-far--flash)
4. [Autocomplete & Snippet (Blink.cmp)](#4-autocomplete--snippet-blinkcmp)
5. [LSP & Chỉnh sửa mã nguồn](#5-lsp--chỉnh-sửa-mã-nguồn)
6. [File Explorer, Git & Session](#6-file-explorer-git--session)
7. [Diagnostics, TODO & Trouble](#7-diagnostics-todo--trouble)
8. [Debug (DAP)](#8-debug-dap)
9. [Tùy chọn hiển thị (UI Toggles)](#9-tùy-chọn-hiển-thị-ui-toggles)

---

### 1. Điều hướng cửa sổ & Thao tác chung
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Ctrl + h / j / k / l` | Di chuyển focus sang cửa sổ Trái / Dưới / Trên / Phải | Normal |
| `Ctrl + Phím mũi tên` | Chỉnh kích thước cửa sổ (chiều cao/chiều rộng) | Normal |
| `Alt + j` | Di chuyển dòng / khối code được chọn xuống dưới | Normal / Insert / Visual |
| `Alt + k` | Di chuyển dòng / khối code được chọn lên trên | Normal / Insert / Visual |
| `Alt + Phím mũi tên Trái` | Nhảy lùi vị trí con trỏ trong jumplist | Normal |
| `Alt + Phím mũi tên Phải` | Nhảy tiến vị trí con trỏ trong jumplist | Normal |
| `Ctrl + s` | Lưu file hiện tại và về Normal mode | Normal / Insert / Visual |
| `Esc` | Xóa highlight tìm kiếm (`nohlsearch`) và tắt bộ gõ IME (nếu có `fcitx5-remote`/`fcitx-remote`) | Normal |
| `Esc Esc` | Thoát Terminal mode về Normal mode | Terminal |
| `Ctrl + /` / `Ctrl + _` | Bật / tắt Floating Terminal | Normal / Terminal |
| `Ctrl + d` / `Ctrl + u` | Cuộn nửa trang (`neoscroll.nvim`) và tự động căn giữa (`zz`) sau khi cuộn xong | Normal / Visual |
| `n` / `N` | Di chuyển đến kết quả tìm kiếm kế tiếp / trước đó và căn giữa | Normal |
| `<` / `>` | Thụt lề trái / phải (giữ nguyên vùng chọn trong Visual mode) | Visual |
| `]q` / `[q` | Chuyển đến mục Quickfix List kế tiếp / trước đó | Normal |
| `q` | Đóng các cửa sổ tài liệu / popup (`help`, `man`, `qf`, `checkhealth`, `notify`, `query`, `startuptime`, `tsplayground`, `PlenaryTestPopup`) | Normal (local buffer) |
| `Space + ?` | Mở bảng tra cứu phím tắt (`which-key`) | Normal |

---

### 2. Quản lý Buffer
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Shift + l` / `]b` | Chuyển đến buffer kế tiếp | Normal |
| `Shift + Tab` / `Shift + h` / `[b` | Chuyển đến buffer trước đó | Normal |
| `Space + ,` / `Space + bb` | Chuyển đổi buffer qua FZF | Normal |
| `Space + bd` | Đóng buffer hiện tại | Normal |
| `Space + bo` | Đóng tất cả các buffer khác (giữ lại buffer chưa lưu và báo cảnh báo) | Normal |
| `Space + bp` | Ghim / Bỏ ghim buffer hiện tại (Toggle Pin) | Normal |
| `Space + bP` | Đóng toàn bộ buffer không được ghim | Normal |
| `Space + br` | Đóng toàn bộ buffer nằm bên phải buffer hiện tại | Normal |
| `Space + bl` | Đóng toàn bộ buffer nằm bên trái buffer hiện tại | Normal |
| `Space + b + 1..9` | Chuyển trực tiếp tới buffer theo số thứ tự (ví dụ: `<leader>b1`) | Normal |

---

### 3. Tìm kiếm & Thay thế (FZF-Lua, Grug-Far & Flash)
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Space + Space` / `Space + ff` | Tìm kiếm file trong thư mục làm việc hiện tại (`fzf-lua.files`, hai phím tắt tương đương nhau) | Normal |
| `Space + /` / `Space + sg` | Tìm kiếm nội dung văn bản (Live Grep) trong thư mục làm việc hiện tại | Normal |
| `Space + fr` | Mở danh sách file gần đây (Recent Files) | Normal |
| `Space + fb` / `Space + sb` | Danh sách và tìm kiếm buffer đang mở | Normal |
| `Space + ft` | Bật / tắt Floating Terminal | Normal |
| `Space + sw` | Tìm kiếm từ dưới vị trí con trỏ (Grep Word) | Normal |
| `Space + sr` | Mở giao diện Search & Replace toàn dự án (`grug-far`) | Normal / Visual |
| `Space + sR` | Mở Search & Replace trong file hiện tại (`grug-far`) | Normal |
| `Space + ss` | Tìm kiếm symbol LSP trong file hiện tại | Normal |
| `Space + sh` | Tra cứu tài liệu trợ giúp (Help Tags) | Normal |
| `Space + sk` | Tra cứu danh sách phím tắt | Normal |
| `Ctrl + d` / `Ctrl + u` | Cuộn cửa sổ preview xuống / lên bên trong popup `fzf-lua` | Trong `fzf-lua` |
| `s` + 2 ký tự | Hiển thị nhãn và nhảy đến vị trí đích (`flash.nvim`) | Normal / Visual / Operator |
| `S` | Nhảy đến node cú pháp Treesitter | Normal / Operator |
| `r` | Remote Flash trong khi thực thi operator | Operator |
| `R` | Mở rộng vùng chọn theo AST Treesitter | Operator / Visual |
| `Ctrl + s` | Bật / tắt Flash Search khi đang nhập `/` hoặc `?` | Command-line |

---

### 4. Autocomplete & Snippet (Blink.cmp)
| Phím tắt | Ngữ cảnh | Hành vi |
| :--- | :--- | :--- |
| `<Tab>` | Menu gợi ý mở | Chọn mục kế tiếp trong danh sách |
| `<Tab>` | Đang trong Snippet / Placeholder | Nhảy tới placeholder tiếp theo (bôi đen ở Select mode) |
| `<S-Tab>` | Menu gợi ý mở | Chọn mục trước đó trong danh sách |
| `<S-Tab>` | Đang trong Snippet / Placeholder | Nhảy lùi lại placeholder trước |
| `<CR>` (Enter) | Menu gợi ý mở | Chấp nhận mục đang chọn |
| `<C-y>` | Menu gợi ý mở | Chấp nhận mục đang chọn |
| `<C-n>` / `<C-p>` | Menu gợi ý mở | Di chuyển xuống / lên trong danh sách gợi ý |
| `<Down>` / `<Up>` | Menu gợi ý mở | Di chuyển xuống / lên trong danh sách gợi ý |

#### Cơ chế Select mode khi điền Placeholder:
1. Khi snippet được kích hoạt, con trỏ đặt tại tham số đầu tiên ở **Select mode** (`-- SELECT --`).
2. Gõ ký tự đầu tiên của tên biến: Neovim xóa phần placeholder gợi ý và chuyển sang **Insert mode**.
3. Gõ tiếp phần còn lại của tên biến nếu cần.
4. Bấm `<Tab>`: Con trỏ nhảy đến tham số kế tiếp và quay lại **Select mode**.
5. Bấm `<Esc>` khi muốn thoát khỏi snippet session.

---

### 5. LSP & Chỉnh sửa mã nguồn
Các phím tắt LSP gắn trực tiếp vào buffer khi có LSP client kết nối (`LspAttach`), ngoại trừ `Space + cd`, `[d`, `]d`, `Space + cm`, `Space + cl`, `Space + cf`, `Space + cL` có hiệu lực toàn cục.

| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `gd` | Nhảy đến định nghĩa (Go to Definition qua `fzf-lua`) | Normal (`LspAttach`) |
| `gD` | Nhảy đến khai báo (Go to Declaration) | Normal (`LspAttach`) |
| `gi` / `gri` | Nhảy đến phần triển khai (Go to Implementation qua `fzf-lua`) | Normal (`LspAttach`) |
| `grr` | Liệt kê danh sách tham chiếu (References qua `fzf-lua`) | Normal (`LspAttach`) |
| `K` | Xem tài liệu hover của symbol dưới con trỏ | Normal (`LspAttach`) |
| `Space + cr` | Đổi tên symbol trên toàn workspace (Rename) | Normal (`LspAttach`) |
| `Space + ca` | Danh sách code action tại con trỏ | Normal (`LspAttach`) |
| `Space + cd` | Hiển thị chi tiết diagnostic tại dòng hiện tại | Normal |
| `Space + cf` | Format mã nguồn file hiện tại (`conform.nvim`, fallback LSP) | Normal / Visual |
| `Space + cL` | Lint buffer hiện tại (`nvim-lint`) | Normal |
| `Space + cm` | Mở bảng quản lý Mason (`:Mason`) | Normal |
| `Space + cl` | Kiểm tra tình trạng LSP qua `:checkhealth vim.lsp` | Normal |
| `[d` / `]d` | Chuyển đến diagnostic trước đó / kế tiếp | Normal |
| `gcc` | Bật / tắt comment dòng hiện tại | Normal |
| `gc` | Bật / tắt comment vùng chọn | Visual |
| `Ctrl + a` / `Ctrl + x` | Tăng / giảm giá trị tại con trỏ (`dial.nvim`: số thập phân, hex, ngày `%Y-%m-%d` và `%Y/%m/%d`, semver, casing `camelCase`/`snake_case`/`PascalCase`/`SCREAMING_SNAKE_CASE`, `true`/`false`, `&&`/`\|\|`, `==`/`!=`) | Normal / Visual |
| `g Ctrl + a` / `g Ctrl + x` | Tăng / giảm lũy tiến nhiều dòng trong vùng chọn (`dial.nvim`) | Visual |
| `ys` + motion + ký tự | Thêm cặp ký tự bao quanh (ví dụ: `ysiw"`) | Normal |
| `cs` + cũ + mới | Đổi cặp ký tự bao quanh (ví dụ: `cs"'`) | Normal |
| `ds` + ký tự | Xóa cặp ký tự bao quanh (ví dụ: `ds"`) | Normal |
| `cia` / `daa` | Thay đổi / xóa tham số hàm (`mini.ai`) | Normal |
| `cif` / `daf` | Thay đổi / xóa lời gọi hàm (`function call`, `mini.ai`) | Normal |
| `cit` / `dat` | Thao tác bên trong / toàn bộ cặp thẻ tag (`mini.ai`) | Normal |
| `p` | Dán đè lên vùng chọn mà không ghi đè clipboard | Visual |

---

### 6. File Explorer, Git & Session
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Space + e` | Bật / tắt File Explorer (`nvim-tree`) | Normal |
| `Enter` / `o` / `l` / `Phím mũi tên Phải` | Mở file hoặc mở/đóng thư mục mà không đổi root ra ngoài CWD (bên trong `nvim-tree`) | Normal (`NvimTree`) |
| `h` / `Phím mũi tên Trái` | Đóng thư mục hiện tại hoặc thư mục cha mà không vượt quá root CWD (bên trong `nvim-tree`) | Normal (`NvimTree`) |
| `Space + gg` | Mở LazyGit floating window | Normal |
| `]c` / `[c` | Di chuyển đến Git Hunk kế tiếp / trước đó | Normal (`gitsigns`) |
| `Space + gp` | Xem trước nội dung Git Hunk (Preview) | Normal (`gitsigns`) |
| `Space + gb` | Xem thông tin Git Blame của dòng hiện tại | Normal (`gitsigns`) |
| `Space + gs` | Stage / Unstage Git Hunk tại vị trí con trỏ | Normal (`gitsigns`) |
| `Space + gr` | Revert (Reset) Git Hunk tại vị trí con trỏ | Normal (`gitsigns`) |
| `Space + gd` | So sánh file hiện tại với git index (`gitsigns.diffthis`) | Normal (`gitsigns`) |
| `Space + gD` | Mở Diffview toàn bộ dự án | Normal |
| `Space + gh` | Xem lịch sử commit của file (`DiffviewFileHistory`) | Normal |
| `]x` / `[x` | Di chuyển đến conflict kế tiếp / trước đó (buffer đang có conflict) | Normal (`git-conflict`) |
| `Space + gcn` / `Space + gcp` | Di chuyển đến conflict kế tiếp / trước đó (buffer đang có conflict) | Normal (`git-conflict`) |
| `Space + gco` / `Space + gct` | Giữ phần ours (HEAD) / theirs (incoming) tại con trỏ | Normal / Visual (`git-conflict`) |
| `Space + gcb` / `Space + gc0` | Giữ cả hai phần / bỏ cả hai phần tại con trỏ | Normal / Visual (`git-conflict`) |
| `Space + qs` | Khôi phục session của thư mục hiện tại | Normal |
| `Space + ql` | Khôi phục session gần nhất | Normal |
| `Space + qd` | Ngừng lưu session khi thoát Neovim (`persistence.stop()`, không đóng Neovim) | Normal |

---

### 7. Diagnostics, TODO & Trouble
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `]t` / `[t` | Chuyển đến comment TODO kế tiếp / trước đó | Normal |
| `Space + st` | Tìm kiếm comment TODO qua FZF | Normal |
| `Space + xt` | Mở danh sách TODO trong panel Trouble | Normal |
| `Space + xx` | Mở toàn bộ Diagnostics trong Trouble | Normal |
| `Space + xX` | Mở Diagnostics của riêng buffer hiện tại | Normal |
| `Space + cs` | Mở cây Symbols trong Trouble | Normal |
| `Space + xl` | Mở Location List trong Trouble | Normal |
| `Space + xq` | Mở Quickfix List trong Trouble | Normal |

---

### 8. Debug (DAP)
Hỗ trợ GDB native DAP (`gdb --interpreter=dap`) cho C/C++, Delve cho Go (`nvim-dap-go`) và Xdebug cổng `9003` cho PHP (`php-debug-adapter`).

| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `F5` / `Space + dc` | Chạy tới breakpoint kế tiếp, hoặc bắt đầu debug | Normal |
| `F9` / `Space + db` | Toggle breakpoint tại dòng hiện tại | Normal |
| `Space + dB` | Đặt breakpoint có điều kiện (nhập `Breakpoint condition: `) | Normal |
| `F10` / `Space + do` | Step Over | Normal |
| `F11` / `Space + di` | Step Into | Normal |
| `F12` / `Space + dO` | Step Out | Normal |
| `Space + dh` | Xem giá trị biến dưới con trỏ (Hover) | Normal |
| `Space + dr` | Bật / tắt REPL debug console | Normal |
| `Space + du` | Bật / tắt DAP UI (panel Scopes/Watches/Stacks) | Normal |
| `Space + dt` | Kết thúc phiên debug (Terminate) | Normal |
| `Space + dgt` | Debug test Go gần con trỏ nhất | Normal (chỉ buffer `go`) |
| `Space + dgl` | Debug lại test Go vừa chạy lần trước | Normal (chỉ buffer `go`) |

---

### 9. Tùy chọn hiển thị (UI Toggles)
| Phím tắt | Chức năng | Chế độ |
| :--- | :--- | :--- |
| `Space + uh` | Bật / tắt gợi ý kiểu dữ liệu (Inlay Hints) | Normal |
| `Space + ud` | Bật / tắt thông báo lỗi inline (Inline Diagnostics) | Normal |
| `Space + ub` | Bật / tắt Git blame dạng virtual text theo dòng | Normal (`gitsigns`) |
| `Space + uc` | Bật / tắt sticky context (Treesitter) ở đầu cửa sổ | Normal |
