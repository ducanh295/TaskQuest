📜 BẢN THIẾT KẾ TỔNG THỂ DỰ ÁN: TASKQUEST (BẢN BETA)
1. TỔNG QUAN DỰ ÁN (PROJECT OVERVIEW)
Tên dự án: TaskQuest - Gamified To-do List & Productivity Tracker.

Mục tiêu (The North Star): Giải quyết triệt để căn bệnh trì hoãn, mất cân bằng thời gian (của Sếp và sinh viên nói chung) bằng cách biến việc quản lý công việc (To-do list) thành một trò chơi nhập vai (RPG) với cơ chế thưởng - phạt rõ ràng.

Đối tượng (Target User): Sinh viên, người đi làm muốn duy trì kỷ luật bản thân.

Phạm vi (Scope): Bản Beta (Preview) tập trung hoàn thành luồng cốt lõi: Tạo Task ➔ Hoàn thành ➔ Lên cấp/Nhận Vàng ➔ Xử phạt trễ hạn. Các tính năng như Widget màn hình chính, Co-op Tổ đội, Boss lớn sẽ dời sang bản Full.

2. KIẾN TRÚC KỸ THUẬT (TECH STACK)
Frontend (Mobile App): Flutter (Sử dụng BLoC Pattern để quản lý trạng thái, thư viện Dio để gọi API). Kiến trúc Clean Architecture cơ bản (chia Domain và Presentation).

Backend (REST API): Node.js (Express.js framework). Xử lý mọi logic kinh tế game để chống gian lận.

Database: PostgreSQL (Có thể dùng qua dịch vụ Supabase) hoặc MongoDB.

3. CƠ CHẾ HOẠT ĐỘNG LÕI (CORE GAME ECONOMY & ANTI-CHEAT)
Nguyên tắc tối thượng: "Mọi thay đổi chỉ số đều do Backend (Node.js) quyết định, Flutter chỉ là giao diện hiển thị".

A. Hệ thống Thuộc tính Nhân vật (Hero Stats)
Cấp độ (Level) & Kinh nghiệm (EXP): Tích lũy đủ 100 EXP để thăng cấp.

Sinh lực (HP - 100/100): Máu không tự hồi. Quá deadline sẽ bị trừ HP.

Năng lượng (Energy - 100/100): Resets mỗi ngày lúc 00:00. Dùng để chống hack/spam task. Mỗi task tạo ra/nhận vào đều trừ Energy. Hết Energy thì không được nhận thêm điểm.

Vàng (Gold): Tiền tệ trong game, kiếm được từ làm Task, dùng để sinh tồn trong Shop.

B. Hệ thống Nhiệm vụ (Quest) & Trọng số (Weighting)
Người dùng tự chọn độ khó, hệ thống Backend sẽ áp dụng công thức cố định:

Mức Dễ (Cấp 1): Tốn 10 Energy ➔ Hoàn thành: Nhận 10 EXP, 5 Vàng ➔ Trễ hạn: Trừ 10 HP.

Mức Vừa (Cấp 2): Tốn 20 Energy ➔ Hoàn thành: Nhận 20 EXP, 10 Vàng ➔ Trễ hạn: Trừ 20 HP.

Mức Khó (Cấp 3): Tốn 30 Energy ➔ Hoàn thành: Nhận 30 EXP, 15 Vàng ➔ Trễ hạn: Trừ 30 HP.

C. Cửa hàng Sinh tồn (Item Shop - Cơ chế Đốt Vàng)
Bình Máu (Health Potion - Giá 50 Vàng): Hồi 20 HP. Dành cho người lười muốn chuộc lỗi.

Khiên Bảo Hộ (Streak Freeze - Giá 150 Vàng): Đóng băng trừng phạt 1 ngày.

D. Cơ chế Báo động (Opt-in)
Mặc định là TẮT.

Sử dụng "Local Notifications" (Thông báo cục bộ trên điện thoại) để nhắc nhở trước giờ Deadline, không dùng Background Task chạy ngầm để tiết kiệm pin.

4. DANH SÁCH GIAO DIỆN YÊU CẦU (UI/UX)
Sử dụng tài nguyên đồ họa 2D Pixel Art miễn phí (Itch.io, Kenney.nl) thay vì 3D để tối ưu hiệu năng.

Dashboard (Màn hình chính):

Thanh trạng thái nhân vật: HP (Đỏ), Energy (Xanh dương), EXP (Vàng), Level, Tiền Vàng.

Danh sách Task hôm nay (Kèm thời hạn, độ khó). Có nút Check (Hoàn thành) tích hợp gọi API.

Create Quest (Tạo nhiệm vụ):

Form nhập: Tên Task, Phân loại (Học/Làm/Cá nhân), Độ Khó, Deadline (Giờ/Ngày).

Shop (Cửa hàng):

Danh sách 2 vật phẩm (Bình Máu, Khiên). Có logic vô hiệu hóa nút bấm nếu không đủ Vàng.

5. DANH SÁCH REST API (HỢP ĐỒNG KẾT NỐI BACKEND - FRONTEND)
(Node.js sẽ mở các cổng sau để Flutter giao tiếp)

A. API User:

POST /api/users/register: Khởi tạo nhân vật mới.

GET /api/users/profile: Trả về dữ liệu HP, EXP, Gold, Level để App cập nhật giao diện.

B. API Nhiệm vụ (Quest):

GET /api/tasks: Lấy danh sách task trong ngày.

POST /api/tasks: Tạo task mới (Frontend gửi Tên, Độ khó, Hạn chót).

POST /api/tasks/:id/complete: (Cốt lõi) Frontend báo "Đã xong". Backend trừ Energy, cộng EXP/Vàng, xử lý Level Up và trả JSON kết quả về.

C. API Cửa hàng (Shop):

POST /api/shop/buy: Frontend yêu cầu mua đồ. Backend kiểm tra số dư Vàng, trừ Vàng, cộng HP/Vật phẩm.

D. Cronjob (Tiến trình chạy ngầm trên Server):

Hệ thống Node.js tự động kích hoạt vào lúc 00h00 mỗi ngày: Quét toàn bộ Task trễ hạn của ngày hôm đó ➔ Tự động trừ HP của User tương ứng ➔ Reset lại 100 Energy cho mọi User để bắt đầu ngày mới.