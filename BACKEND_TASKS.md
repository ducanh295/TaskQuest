# 📝 DANH SÁCH NHIỆM VỤ BACKEND NODE.JS (TASKQUEST)

> File này là "Bản đồ thi công" chi tiết từng bước để code Backend. Ta sẽ đi từ trên xuống dưới, làm đến đâu đánh dấu `[x]` đến đó.

---

## 🟢 GIAI ĐOẠN 1: KHỞI TẠO PROJECT & CẤU TRÚC
- [ ] Tạo thư mục `backend` bên trong thư mục dự án TaskQuest.
- [ ] Chạy lệnh `npm init -y` để khởi tạo Node.js project.
- [ ] Cài đặt thư viện chính: `npm i express mongoose dotenv cors bcryptjs jsonwebtoken node-cron`
- [ ] Cài đặt thư viện dev: `npm i -D nodemon`
- [ ] Tạo cấu trúc thư mục MVC: `config/`, `models/`, `controllers/`, `routes/`, `middlewares/`, `utils/`.
- [ ] Cấu hình script `npm run dev` trong `package.json` để chạy bằng nodemon.

---

## 🟢 GIAI ĐOẠN 2: DATABASE & SERVER CƠ BẢN
- [ ] Tạo file `.env` chứa chuỗi kết nối MongoDB Atlas (`MONGO_URI`) và khóa bí mật (`JWT_SECRET`).
- [ ] Code `config/db.js`: Hàm kết nối tới MongoDB qua Mongoose.
- [ ] Code `server.js`: Khởi tạo Express app, gọi hàm kết nối DB, setup CORS, JSON parsing và test route cổng 5000.

---

## 🟢 GIAI ĐOẠN 3: XÂY DỰNG MODELS (LUẬT LỆ DATABASE)
- [ ] Code `models/User.js`: Thông tin sinh tồn, level, tài sản.
- [ ] Code `models/Quest.js`: Thông tin task, độ khó E/C/S, trạng thái.
- [ ] Code `models/ShopItem.js` và `models/Inventory.js`.
- [ ] **[MẸO TẠM THỜI]:** Tạo cứng 1 User mẫu trong MongoDB Compass. Ta sẽ dùng `_id` của User này làm "Dummy User" để test mọi chức năng tiếp theo mà không cần đăng nhập.

---

## 🟢 GIAI ĐOẠN 4: CỐT LÕI TRÒ CHƠI (GAME LOGIC & QUESTS) - ƯU TIÊN
- [ ] Code `utils/gameLogic.js`: Tính `calculateExpMax(level)` và `getCharacterStage(level)`.
- [ ] Code `controllers/questController.js`:
    - API `GET /quests`: Lấy danh sách task của Dummy User.
    - API `POST /quests`: Tạo task mới (Tự động điền phần thưởng E/C/S).
    - API `PUT /quests/:id`: Chỉnh sửa task.
    - API `DELETE /quests/:id`: Xóa bỏ task.
    - **[QUAN TRỌNG NHẤT] API `POST /quests/:id/complete` (Hoàn thành task):**
        1. Kiểm tra User còn Energy không?
            - CÒN Energy → Trừ Energy, Cộng EXP và Gold.
            - HẾT Energy → Vẫn complete quest nhưng **KHÔNG nhận EXP/Gold** (chống spam).
        2. Chuyển status quest thành `completed`.
        3. Nếu có thưởng: Kiểm tra `exp >= exp_max` → **LEVEL UP** (tăng hp_max +10, energy_max +5, đổi character_stage, hồi đầy HP/Energy).
- [ ] Code `routes/questRoutes.js`: Gắn API quest vào router.

---

## 🟢 GIAI ĐOẠN 5: PROFILE & SHOP
- [ ] Code `controllers/userController.js`: Lấy thông tin Dummy User để hiện Profile.
- [ ] Code `controllers/shopController.js`:
    - API `GET /shop/items`: Lấy danh sách đồ bán.
    - API `POST /shop/buy/:itemId`: Kiểm tra đủ Gold → Trừ Gold → Thêm vào Inventory.
    - API `POST /inventory/use/:itemId`: Sử dụng vật phẩm:
        - Bình Máu → `hp += 20` (không vượt hp_max), `quantity -= 1`.
        - Khiên → `shield_count += 1`, `quantity -= 1`.

---

## 🟢 GIAI ĐOẠN 6: CRONJOB (SỰ KIỆN NỬA ĐÊM)
- [ ] Code `utils/cronjobs.js`:
    - Reset Energy.
    - Quét quest trễ hạn -> Trừ HP -> Kiểm tra Shield -> Giáng cấp nếu hết HP.

---

## 🟢 GIAI ĐOẠN 7: HỆ THỐNG AUTH (XÁC THỰC) - DỜI XUỐNG ĐÂY
- [ ] Code `controllers/authController.js`: API Register, Login (băm pass, tạo JWT).
- [ ] Code `routes/authRoutes.js`.
- [ ] Code `middlewares/authMiddleware.js`: Chặn ở cửa kiểm tra Token. Thay thế "Dummy User" bằng User thật từ Token.

---

## 🟢 GIAI ĐOẠN 8: KIỂM THỬ TỔNG THỂ VỚI FLUTTER
- [ ] Tích hợp API vào app Flutter và test toàn bộ luồng.
