# Cơ chế hoạt động ngầm (Implicit Behaviors)

Tài liệu mô tả các hành vi tự động và cơ chế chạy ngầm trong cấu hình Neovim.

---

### 1. Tự động lưu tệp (Auto-Save) và bỏ qua Format/Lint ngầm
* **Cơ chế:** Kích hoạt qua sự kiện `FocusLost` và `BufLeave` khi buffer đang mở có chỉnh sửa chưa lưu, không phải `readonly` và có `buftype == ""`.
* **Hành vi:** Đặt biến `vim.g.auto_saving = true` trong lúc gọi `pcall(vim.cmd, "silent! update")`, sau đó đặt lại `false`. Cả `conform.nvim` (`format_on_save`) và `nvim-lint` (`BufWritePost`/`BufReadPost`) đều kiểm tra `vim.g.auto_saving` để bỏ qua format và lint khi đang auto-save ngầm, tránh nhảy con trỏ hoặc gián đoạn khi chuyển buffer. Khi lưu thủ công bằng `:w` hoặc `<C-s>`, formatter và linter vẫn chạy bình thường.
* **Tệp cấu hình:** [`lua/config/autocmds.lua`](../lua/config/autocmds.lua), [`lua/plugins/formatting.lua`](../lua/plugins/formatting.lua), [`lua/plugins/lint.lua`](../lua/plugins/lint.lua)

---

### 2. Tự động nhận diện thư mục gốc dự án (`root.lua`) và Session CWD
* **Cơ chế:** Autocmd trên `BufEnter` và `BufReadPost` xác định root theo 4 tầng `root_markers`:
  1. Workspace / monorepo: `go.work`, `pnpm-workspace.yaml`, `turbo.json`, `nx.json`, `lerna.json`
  2. Language root: `composer.json`, `artisan`, `go.mod`, `package.json`, `deno.json`, `pyproject.toml`, `setup.py`, `setup.cfg`, `Cargo.toml`
  3. Build / config: `requirements.txt`, `Pipfile`, `CMakeLists.txt`, `compile_commands.json`, `Makefile`, `configure.ac`, `meson.build`
  4. Git fallback: `.git`
* **Ngoại lệ thư viện ngoài:** Bỏ qua URI ảo (`^%a+://`), `.cargo`, `go/pkg/mod`, `GOROOT`/`GOMODCACHE`, và `node_modules`. Với đường dẫn chứa `vendor/`, giữ nguyên CWD nếu file nằm trong `<cwd>/vendor/`; nếu mở trực tiếp file bên trong `vendor/` khi CWD khác với thư mục dự án, kiểm tra thư mục cha ngay trước `vendor/` có `composer.json` hoặc `go.mod` để đổi CWD về thư mục dự án đó.
* **Cache & Session:** Kết quả được cache theo buffer qua `vim.b.project_root` kèm `vim.b.project_root_path` (tính lại nếu buffer đổi tên), đồng thời cập nhật `vim.g.last_project_root`. Khi `PersistenceSavePre` chạy, nếu CWD hiện tại khác `vim.g.last_project_root`, session tự chuyển về `last_project_root` trước khi lưu và đóng `nvim-tree`.
* **Tệp cấu hình:** [`lua/config/root.lua`](../lua/config/root.lua), [`lua/plugins/session.lua`](../lua/plugins/session.lua)

---

### 3. Cách ly trạng thái bộ gõ Fcitx5 theo từng Buffer
* **Cơ chế:** Gọi trực tiếp binary `fcitx5-remote` (hoặc `fcitx-remote`) đồng bộ qua `vim.fn.system({ cmd, ... })` (truyền mảng tham số để không mở shell con).
* **Hành vi:**
  * `InsertLeavePre`: Đọc trạng thái IME của buffer hiện tại lưu vào `buffer_states[bufnr]`, rồi ép chuyển về tiếng Anh.
  * `InsertEnter` / `BufEnter` / `FocusGained`: Khôi phục trạng thái đã lưu của buffer hiện tại (hoặc trạng thái hệ thống ban đầu `initial_state`) nếu đang ở Insert mode; ngược lại ép tắt IME.
  * `FocusLost` / `VimLeavePre`: Khôi phục `initial_state` của hệ thống bên ngoài Neovim.
  * `CmdlineLeave` và `<Esc>` ở Normal mode: Ép tắt IME.
  * **Danh sách bỏ qua:** Tự tắt IME trên các filetype `NvimTree`, `fzf`, `lazy`, `mason`, `checkhealth`, `help` và các buftype `terminal`, `nofile`, `quickfix`, `prompt`.
* **Tệp cấu hình:** [`lua/config/fcitx5.lua`](../lua/config/fcitx5.lua), [`lua/config/keymaps.lua`](../lua/config/keymaps.lua)

---

### 4. Mason Bootstrap theo Filetype, Vue Hybrid Mode & SQL theo dự án
* **Cơ chế:** Khi `nvim-lspconfig` nạp ở `BufReadPre`/`BufNewFile`, Mason làm mới registry và tự cài nhóm gói core (`lua-language-server`, `stylua`, `json-lsp`, `yaml-language-server`). Khi mở buffer thuộc `C/C++`, `Go`, `PHP`/`Blade`, `SQL` hoặc `Web`, autocmd `FileType` (chỉ chạy một lần mỗi phiên cho mỗi bundle và bỏ qua khi chạy `--headless`) sẽ cài gói công cụ của ngôn ngữ đó nếu binary nền tảng (`go`, `npm`, `php`, `composer`) tồn tại trong `PATH`; riêng `C/C++` chỉ đưa `clangd` và `clang-format` vào hàng đợi cài đặt của Mason khi chưa có sẵn trong `PATH`.
* **Vue Hybrid Mode:** `mason-lspconfig` loại trừ `ts_ls` và `volar` khỏi `automatic_enable`. Thay vào đó `vtsls` được cấu hình kèm `@vue/typescript-plugin` (trỏ tới gói `vue-language-server` của Mason) để xử lý TypeScript trong `.vue`, còn `vue_ls` xử lý HTML/CSS và chuyển tiếp yêu cầu TS sang `vtsls`. Khi `vue-language-server` vừa cài xong, callback `on_installed` cấu hình lại `vtsls`, dừng client `vtsls` cũ và kích hoạt lại `FileType`.
* **SQL theo từng dự án:** `postgres_lsp` chỉ kích hoạt trên buffer `sql` khi thư mục gốc có `postgres-language-server.jsonc` (và nhường nếu dự án con có `.sqls.yml` nằm sâu hơn); khi `postgres_lsp` được chọn, `sqls` bỏ qua attach trên buffer `sql` để tránh chạy trùng 2 LSP. Với các dự án khác (MySQL, SQLite, hoặc buffer `mysql`), `sqls` khởi chạy `sqls -config <root>/.sqls.yml` nếu có `.sqls.yml` (với `cwd` tại thư mục gốc để đường dẫn SQLite tương đối hoạt động đúng), ngược lại dùng `~/.config/sqls/config.yml`. Cả 3 SQL LSP đều bỏ qua buffer URI ảo (`diffview://`, `fugitive://`...); riêng `postgres_lsp` và `sqruff` bỏ qua thêm buffer chưa có đường dẫn file (tránh lỗi panic đường dẫn rỗng của `sqruff`). `postgres_lsp` và `sqls` tắt capability formatting trong `on_init` để nhường định dạng SQL cho `sqruff` LSP với `timeout_by_ft` là `2000ms` trong `conform.nvim`.
* **Tệp cấu hình:** [`lua/plugins/lsp.lua`](../lua/plugins/lsp.lua), [`lua/plugins/lang/c.lua`](../lua/plugins/lang/c.lua), [`lua/plugins/lang/web.lua`](../lua/plugins/lang/web.lua), [`lua/plugins/lang/go.lua`](../lua/plugins/lang/go.lua), [`lua/plugins/lang/php.lua`](../lua/plugins/lang/php.lua), [`lua/plugins/lang/sql.lua`](../lua/plugins/lang/sql.lua)

---

### 5. Tự động nhận diện khoảng thụt lề (`guess-indent.nvim`)
* **Mặc định cấu hình:** `expandtab = true` với độ rộng 2 space (`options.lua`).
* **Cơ chế ghi đè:**
  * `override_editorconfig = false` (mặc định): nếu `.editorconfig` đã thiết lập `indent_style`, `indent_size` hoặc `tab_width` cho buffer, `guess-indent.nvim` dừng xử lý và giữ nguyên giá trị từ `.editorconfig`.
  * Khi `.editorconfig` không định nghĩa thụt lề: trên `BufReadPost`, plugin chạy heuristic phân tích khoảng trắng đầu dòng của nội dung file; trên `BufNewFile`, plugin đăng ký một autocmd `BufWritePost` chạy một lần để nhận diện sau lần lưu đầu tiên.
  * Khi nhận diện Tab (`on_tab_options`), plugin chỉ đặt `expandtab = false` (giữ `tabstop`, `shiftwidth`, `softtabstop` ở `2` theo `options.lua`); khi nhận diện Space (`on_space_options`), plugin đặt `expandtab = true` cùng `tabstop`, `shiftwidth`, `softtabstop` theo số space phát hiện được.
* **Tệp cấu hình:** [`lua/plugins/utilities.lua`](../lua/plugins/utilities.lua), [`lua/config/options.lua`](../lua/config/options.lua)

---

### 6. Các Autocmd & Chỉnh sửa văn bản khác
* **Khôi phục vị trí con trỏ (`last_loc`):** Trên `BufReadPost`, đọc mark `'"'` và đặt lại vị trí con trỏ lần cuối đóng file (chạy một lần mỗi buffer qua `vim.b.last_loc`, bỏ qua `gitcommit` và `gitrebase`).
* **Highlight khi copy (`highlight_yank`):** Trên `TextYankPost`, tô sáng vùng vừa copy bằng nhóm highlight `IncSearch` trong `150ms` qua `vim.hl.on_yank`.
* **Reload file từ đĩa (`checktime` & `FileChangedShellPost`):** Trên `FocusGained`, `TermClose`, `TermLeave` (khi `buftype ~= "nofile"`), chạy `checktime`; khi file trên đĩa thay đổi và buffer được nạp lại, gửi thông báo qua `vim.notify`.
* **Tự tạo thư mục cha (`auto_create_dir`):** Trên `BufWritePre` (bỏ qua URI ảo), gọi `vim.fn.mkdir(..., "p")` để tạo các thư mục cha còn thiếu trước khi ghi file.
* **Cân bằng cửa sổ khi resize (`resize_splits`):** Trên `VimResized`, chạy `noautocmd tabdo wincmd =` và quay lại tab hiện tại bằng `noautocmd tabnext`, tránh kích hoạt các autocmd chuyển cửa sổ trong lúc cân bằng layout.
* **Đóng cửa sổ tài liệu bằng `q` (`close_with_q`):** Đặt `buflisted = false` và gán `q` -> `<cmd>close<cr>` cho `PlenaryTestPopup`, `checkhealth`, `help`, `man`, `notify`, `qf`, `query`, `startuptime`, `tsplayground`.
* **Vô hiệu hóa tự nối comment (`disable_auto_comment`):** Gỡ cờ `c`, `r`, `o` khỏi `formatoptions` trên `FileType` để không tự chèn tiền tố comment khi xuống dòng.
* **Dán đè giữ nguyên clipboard:** Phím `p` ở Visual mode chạy `"_dP`, đưa đoạn văn bản bị thay thế vào black-hole register để giữ nguyên nội dung clipboard.
* **Biến đổi giá trị (`dial.nvim`):** `Ctrl + a` / `Ctrl + x` (và `g Ctrl + a` / `g Ctrl + x` ở Visual mode) hỗ trợ số thập phân, hex, ngày (`%Y-%m-%d`, `%Y/%m/%d`), semver, chuyển vòng casing (`camelCase` -> `snake_case` -> `PascalCase` -> `SCREAMING_SNAKE_CASE`), `true`/`false`, `&&`/`||`, `==`/`!=`.
* **Tự đóng ngoặc & thẻ tag:** `nvim-autopairs` đóng cặp ngoặc/dấu nháy khi gõ trong Insert mode; `nvim-ts-autotag` tự đóng và đổi tên thẻ HTML/JSX/Vue/Blade/PHP theo Treesitter.
* **Cuộn màn hình (`neoscroll.nvim`):** `<C-b>`, `<C-f>`, `<C-y>`, `<C-e>`, `zt`, `zz`, `zb` dùng easing bậc hai của `neoscroll`; `<C-u>` và `<C-d>` chạy hàm `ctrl_u`/`ctrl_d` với `info = "center"` để `post_hook` thực hiện `zz` sau khi cuộn xong.
* **Hiển thị đường kẻ thụt lề (`indent-blankline.nvim`):** Hiển thị ký tự `│` theo độ thụt lề và đổi màu scope theo node Treesitter chứa con trỏ.
* **Ẩn Diagnostics khi có Git Conflict (`git-conflict.nvim`):** Giữ `disable_diagnostics = false` trong cấu hình plugin (tránh lỗi gọi `vim.diagnostic.disable()` đã bị gỡ ở Neovim 0.12) và tự tắt/bật diagnostics theo buffer qua `vim.diagnostic.enable(false/true, { bufnr = bufnr })` trên các event `GitConflictDetected` / `GitConflictResolved`.
* **Hiển thị file ẩn trong `nvim-tree`:** Đặt `filters.git_ignored = true`, `filters.dotfiles = false`, `filters.custom = { "^\\.git$" }`, `filters.exclude = { ".env", ".env.*" }` để hiện các dotfile cấu hình, ẩn thư mục `.git`, ẩn các mục trong `.gitignore` nhưng vẫn giữ file `.env` hiển thị.
