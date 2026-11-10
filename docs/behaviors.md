# Cơ chế hoạt động ngầm (Implicit Behaviors)

Tài liệu mô tả các hành vi tự động và thiết lập ngầm trong cấu hình Neovim nhằm tránh nhầm lẫn trong quá trình sử dụng.

---

### 1. Tự động lưu tệp (Auto-Save)
* **Cơ chế:** Kích hoạt qua sự kiện `FocusLost` (chuyển sang cửa sổ ứng dụng khác) và `BufLeave` (chuyển sang buffer khác).
* **Hành vi:** Mọi thay đổi chưa lưu sẽ tự động ghi xuống ổ đĩa (`update`). Thao tác này kéo theo linter và formatter tự động thực thi nếu tệp có cấu hình tương ứng.
* **Tệp cấu hình:** [`lua/config/autocmds.lua`](../lua/config/autocmds.lua)

---

### 2. Dán đè vùng chọn giữ nguyên Clipboard
* **Mặc định Neovim:** Khi bôi đen đoạn văn bản và nhấn `p` để dán đè, nội dung bị thay thế sẽ ghi đè vào clipboard hệ thống.
* **Cơ chế cấu hình:** Phím `p` trong Visual mode được gán lệnh `["_dP]`, chuyển đoạn văn bản bị thay thế vào black-hole register. Dữ liệu trong clipboard được giữ nguyên để tiếp tục dán nhiều lần.
* **Tệp cấu hình:** [`lua/config/keymaps.lua`](../lua/config/keymaps.lua)

---

### 3. Biến đổi dữ liệu mở rộng với `Ctrl + a` và `Ctrl + x` (`dial.nvim`)
* **Mặc định Neovim:** Chỉ hỗ trợ tăng hoặc giảm giá trị số nguyên.
* **Cơ chế cấu hình:**
  * Giá trị boolean: Đổi chiều giữa `true` và `false`.
  * Quy ước đặt tên biến (Casing): Chuyển đổi vòng tròn giữa các định dạng `camelCase` $\rightarrow$ `snake_case` $\rightarrow$ `PascalCase` $\rightarrow$ `SCREAMING_SNAKE_CASE`.
  * Ngày tháng và số nguyên: Tăng hoặc giảm theo đơn vị chuẩn.
* **Tệp cấu hình:** [`lua/plugins/dial.lua`](../lua/plugins/dial.lua)

---

### 4. Vô hiệu hóa tự động nối dòng comment
* **Mặc định Neovim:** Nhấn `Enter` hoặc `o` trên dòng chú thích sẽ tự động chèn ký tự comment (`//`, `#`...) ở dòng kế tiếp.
* **Cơ chế cấu hình:** Gỡ bỏ các cờ `c`, `r`, `o` khỏi tùy chọn `formatoptions`. Dòng mới luôn là dòng trống.
* **Tệp cấu hình:** [`lua/config/autocmds.lua`](../lua/config/autocmds.lua)

---

### 5. Tự động nhận diện khoảng thụt lề (`guess-indent.nvim`)
* **Mặc định cấu hình:** `expandtab = true` với độ rộng 2 khoảng trắng (space).
* **Cơ chế ghi đè:** Khi mở tệp mã nguồn cụ thể, plugin tự động phân tích cú pháp tệp hiện tại. Nếu tệp sử dụng ký tự Tab (như mã nguồn Go) hoặc 4 khoảng trắng (như Python), cấu hình sẽ tự điều chỉnh theo quy chuẩn của tệp đó mà không làm thay đổi thiết lập toàn cục.
* **Tệp cấu hình:** [`lua/plugins/utilities.lua`](../lua/plugins/utilities.lua)

---

### 6. Tự động khởi tạo thư mục cha khi lưu tệp
* **Cơ chế:** Trước khi ghi tệp (`BufWritePre`), nếu đường dẫn thư mục chứa tệp chưa tồn tại, Neovim tự động thực thi lệnh tạo thư mục đệ quy (`mkdir -p`).
* **Hành vi:** Lưu tệp vào đường dẫn mới (ví dụ: `:w internal/handler/user.go`) không gặp lỗi thiếu thư mục.
* **Tệp cấu hình:** [`lua/config/autocmds.lua`](../lua/config/autocmds.lua)

---

### 7. Cách ly trạng thái bộ gõ Fcitx5 theo từng Buffer
* **Cơ chế:** Giao tiếp trực tiếp với daemon `fcitx5-remote` qua socket Libuv.
* **Hành vi:**
  * Thoát khỏi Insert mode (`Esc`): Bộ gõ tự động chuyển về tiếng Anh để thực thi lệnh Normal mode.
  * Quay lại Insert mode: Tự động khôi phục trạng thái bộ gõ trước đó của riêng buffer hiện tại.
  * Cửa sổ tiện ích: Cưỡng chế tắt bộ gõ tiếng Việt trên các cửa sổ `NvimTree`, `fzf-lua`, `lazy`, `mason`.
* **Tệp cấu hình:** [`lua/config/fcitx5.lua`](../lua/config/fcitx5.lua)

---

### 8. Tự động đóng cặp dấu ngoặc và dấu nháy (`nvim-autopairs`)
* **Cơ chế:** Kích hoạt khi chuyển vào Insert mode.
* **Hành vi:** Khi gõ mở ngoặc `(`, `[`, `{` hoặc dấu nháy `'`, `"`, `` ` ``, Neovim tự động chèn ký tự đóng tương ứng và đặt con trỏ ở giữa. Khi nhấn `Backspace` lúc con trỏ nằm giữa cặp ngoặc rỗng, cả hai ký tự mở và đóng đều được xóa đồng thời.
* **Tệp cấu hình:** [`lua/plugins/utilities.lua`](../lua/plugins/utilities.lua)

---

### 9. Hiệu ứng cuộn màn hình (`neoscroll.nvim`)
* **Cơ chế:** Can thiệp vào các phím cuộn trang chuẩn của Vim (`Ctrl + u`, `Ctrl + d`, `Ctrl + b`, `Ctrl + f`, `zt`, `zz`, `zb`).
* **Hành vi:** Thay vì nhảy tức thì giữa các vị trí dòng, con trỏ và khung nhìn được dịch chuyển với hàm gia tốc bậc hai (quadratic easing). Con trỏ được tạm thời ẩn đi trong quá trình cuộn để tránh nhấp nháy giao diện.
* **Tệp cấu hình:** [`lua/plugins/neoscroll.lua`](../lua/plugins/neoscroll.lua)

---

### 10. Hiển thị đường kẻ thụt lề và phạm vi khối lệnh (`indent-blankline.nvim`)
* **Cơ chế:** Sử dụng ký tự thanh dọc (`│`) tại các mốc thụt lề của buffer.
* **Hành vi:** Kết hợp với cú pháp Treesitter để xác định khối mã nguồn (function, if, for...) mà con trỏ đang đứng, sau đó đổi màu đường kẻ tương ứng để đánh dấu phạm vi (scope) của khối đó.
* **Tệp cấu hình:** [`lua/plugins/indent-blankline.lua`](../lua/plugins/indent-blankline.lua)
