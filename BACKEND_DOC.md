# 📘 BACKEND DOCUMENTATION — TaskQuest API Server (Chi tiết)

---

## 1. THƯ VIỆN VÀ VAI TRÒ

Trước hết cần hiểu: **mỗi thư viện được cài vào là để giải quyết 1 vấn đề cụ thể**. Không cài thừa.

| Thư viện | Cài bằng | Vấn đề nó giải quyết | Nếu không có nó thì sao? |
|----------|----------|----------------------|--------------------------|
| `express` | `npm i express` | Tạo server HTTP, nhận request, trả response. Là "khung xương" của backend. | Phải tự viết server HTTP bằng module `http` thuần Node.js, rất phức tạp |
| `mongoose` | `npm i mongoose` | Giao tiếp với MongoDB: tạo schema, query, insert, update, delete. | Phải viết raw MongoDB query bằng driver thuần, không có validate tự động |
| `bcryptjs` | `npm i bcryptjs` | Mã hóa (hash) mật khẩu. Không ai lưu mật khẩu dạng text trong DB. | Mật khẩu bị lộ ngay nếu DB bị hack |
| `jsonwebtoken` | `npm i jsonwebtoken` | Tạo và giải mã JWT Token — "thẻ ra vào" cho user đã đăng nhập. | Không biết ai đang gọi API, ai cũng truy cập được |
| `cors` | `npm i cors` | Cho phép Flutter/Postman gọi API từ domain khác (Cross-Origin). | Flutter gọi API sẽ bị trình duyệt/hệ thống chặn |
| `dotenv` | `npm i dotenv` | Đọc file `.env` chứa thông tin bí mật (DB password, JWT key). | Phải hardcode mật khẩu trong code → lộ khi push lên GitHub |
| `node-cron` | `npm i node-cron` | Đặt lịch chạy tự động (cronjob 00:00 mỗi ngày). | Phải tự viết `setInterval` hoặc dùng hệ điều hành để hẹn giờ |
| `nodemailer` | `npm i nodemailer` | Gửi email qua Gmail SMTP (gửi mã OTP, reset mật khẩu). | Không gửi được email xác thực → không bảo mật |
| `nodemon` | `npm i -D nodemon` | Dev tool: Tự restart server khi code thay đổi. | Phải tắt → mở lại server mỗi lần sửa code |

---

## 2. LUỒNG KHỞI ĐỘNG SERVER (server.js)

Khi gõ `npm run dev`, mọi thứ bắt đầu từ `server.js`. Từng dòng code chạy theo thứ tự:

```
npm run dev
    │ (nodemon chạy: node server.js)
    │
    ▼
①  require('dotenv').config()
    │   Đọc file .env → nạp vào process.env
    │   Sau dòng này, process.env.MONGO_URI, JWT_SECRET, v.v. mới có giá trị
    │   ⚠️ PHẢI ĐỂ ĐẦU TIÊN, nếu để sau thì các dòng dùng process.env sẽ bị undefined
    │
    ▼
②  const app = express()
    │   Tạo 1 ứng dụng Express (1 cái server ảo)
    │
    ▼
③  app.use(cors())
    │   Middleware #1: Gắn header "Access-Control-Allow-Origin" vào mọi response
    │   → Flutter chạy trên điện thoại mới gọi được API trên máy tính
    │
    ▼
④  app.use(express.json())
    │   Middleware #2: Tự động parse JSON từ body request
    │   → req.body sẽ là Object thay vì raw text
    │   Ví dụ: Flutter gửi {"email":"a@b.com"} → req.body.email = "a@b.com"
    │
    ▼
⑤  app.use('/api/auth', authRoutes)          ← KHÔNG cần token (ai cũng gọi được)
    app.use('/api/quests', protect, questRoutes)  ← CẦN token (protect kiểm tra trước)
    app.use('/api/users', protect, userRoutes)    ← CẦN token
    app.use('/api/shop', protect, shopRoutes)     ← CẦN token
    app.use('/api/admin', protect, adminRoutes)   ← CẦN token
    │   Gắn routes: URL nào → chạy controller nào
    │   Chữ "protect" ở giữa = middleware authMiddleware.js, chạy TRƯỚC controller
    │
    ▼
⑥  connectDB()
    │   Kết nối MongoDB Atlas bằng link trong .env
    │   Nếu kết nối thất bại → process.exit(1) = tắt server luôn
    │
    ▼
⑦  await seedShopItems()
    │   Kiểm tra collection shop_items có trống không?
    │   Trống → tạo sẵn 2 item (Bình Máu + Khiên Bảo Hộ)
    │   Đã có → bỏ qua (không tạo trùng)
    │
    ▼
⑧  startCronJobs()
    │   Đặt lịch: cron.schedule('0 0 * * *', runMidnightLogic)
    │   = Chạy hàm runMidnightLogic lúc 00:00 mỗi ngày
    │
    ▼
⑨  app.listen(5000)
    │   Mở cổng 5000, bắt đầu lắng nghe request từ Flutter
    │   Log: "🚀 Server đang chạy tại: http://localhost:5000"
```

---

## 3. LUỒNG XỬ LÝ 1 REQUEST (từ Flutter đến Database và ngược lại)

**Ví dụ cụ thể: User bấm "Hoàn thành Quest" trên Flutter**

```
Flutter: ApiService.completeQuest("quest_id_123")
    │ 
    │ Gửi HTTP: POST http://10.0.2.2:5000/api/quests/quest_id_123/complete
    │ Header: Authorization: Bearer eyJhbGciOiJIUz...
    │
    ▼
=== BƯỚC 1: Express nhận request ===
    │ 
    │ server.js dòng 36:
    │   app.use('/api/quests', protect, require('./src/routes/questRoutes'))
    │
    │ URL khớp với '/api/quests/*' → chạy tiếp
    │ Nhưng TRƯỚC KHI vào questRoutes, phải qua "protect" trước
    │
    ▼
=== BƯỚC 2: Middleware "protect" kiểm tra token ===
    │
    │ authMiddleware.js:
    │   1. Lấy header: req.headers.authorization = "Bearer eyJhbGci..."
    │   2. Tách token: "Bearer ".split(' ')[1] = "eyJhbGci..."
    │   3. Giải mã: jwt.verify(token, JWT_SECRET) → { id: "user_mongo_id" }
    │      ├── Token đúng → tiếp tục
    │      └── Token sai/hết hạn → trả 401 { message: 'Invalid token!' } → KẾT THÚC
    │   4. Tìm user: User.findById("user_mongo_id").select('-password_hash')
    │      ├── Tìm thấy → req.user = user (gán user vào request)
    │      └── Không thấy → trả 401 { message: 'User not found!' } → KẾT THÚC
    │   5. next() → cho request đi tiếp vào route
    │
    │ TẠI SAO cần bước này?
    │ → Vì quest thuộc về 1 user cụ thể. Nếu không biết AI đang gọi API,
    │   thì không biết trả quest của ai, và ai cũng có thể sửa/xóa quest của người khác.
    │
    ▼
=== BƯỚC 3: Route định tuyến đến đúng controller ===
    │
    │ questRoutes.js dòng 16:
    │   router.post('/:id/complete', completeQuest)
    │   URL "quest_id_123/complete" khớp với pattern "/:id/complete"
    │   → req.params.id = "quest_id_123"
    │   → Gọi hàm completeQuest trong questController.js
    │
    ▼
=== BƯỚC 4: Controller xử lý logic ===
    │
    │ questController.js → completeQuest():
    │
    │   4a. Tìm quest trong DB:
    │       Quest.findById("quest_id_123")
    │       ├── Không tìm thấy → trả 404 "Không tìm thấy quest" → KẾT THÚC
    │       └── Quest.status != 'active' → trả 400 "Quest không còn active" → KẾT THÚC
    │
    │   4b. Tìm user hiện tại (từ req.user đã gán ở bước 2):
    │       User.findById(req.user._id)
    │
    │   4c. ★ GỌI UTILS ★ — Kiểm tra anti-hack:
    │       if (user.level > 100) {
    │           user.level = 100;
    │           user.exp_max = calculateExpMax(100);   ← GỌI gameLogic.js
    │           user.hp_max = calculateHpMax(100);     ← GỌI gameLogic.js
    │           user.energy_max = calculateEnergyMax(100); ← GỌI gameLogic.js
    │       }
    │       TẠI SAO? → Phòng trường hợp có ai dùng tool hack chỉnh level > 100
    │
    │   4d. Kiểm tra năng lượng:
    │       user.energy (100) >= quest.energy_cost (10)?
    │       ├── CÓ → trừ energy, cộng EXP + Gold. rewarded = true
    │       └── KHÔNG → rewarded = false (quest vẫn hoàn thành nhưng KHÔNG được thưởng)
    │       TẠI SAO? → Chống spam: user không thể hoàn thành vô hạn quest 1 ngày
    │       TẠI SAO vẫn cho hoàn thành? → Để quest không trở thành "failed" khi hết hạn
    │
    │   4e. Đánh dấu quest hoàn thành:
    │       quest.status = 'completed'
    │       quest.completed_at = new Date()
    │       quest.save() ← Lưu vào MongoDB
    │
    │   4f. ★ GỌI UTILS ★ — Kiểm tra Level Up (NẾU có thưởng):
    │       while (user.exp >= user.exp_max) {    ← Vòng lặp: có thể lên nhiều cấp 1 lúc
    │           if (user.level >= 100) break;      ← Cap ở 100
    │           if (loopCount > 10000) break;      ← An toàn: không loop vô hạn
    │           user.exp -= user.exp_max;           ← Trừ EXP đã dùng
    │           user.level += 1;                    ← Tăng level
    │           user.exp_max = calculateExpMax(user.level);  ← GỌI gameLogic.js
    │           leveledUp = true;
    │       }
    │       if (leveledUp) {
    │           user.hp_max = calculateHpMax(user.level);      ← GỌI gameLogic.js
    │           user.energy_max = calculateEnergyMax(user.level); ← GỌI gameLogic.js
    │           user.hp = user.hp_max;              ← Hồi đầy HP (phần thưởng lên cấp)
    │           user.energy = user.energy_max;      ← Hồi đầy Energy
    │           user.character_stage = getCharacterStage(user.level); ← GỌI gameLogic.js
    │       }
    │       user.save() ← Lưu user mới vào MongoDB
    │
    │   TẠI SAO dùng while thay if?
    │   → Vì nếu quest rank S cho 45 EXP mà user chỉ cần 30 EXP nữa để lên cấp,
    │     thì 15 EXP thừa phải tràn sang level tiếp theo
    │
    ▼
=== BƯỚC 5: Trả response về Flutter ===
    │
    │ res.json({
    │   success: true,
    │   rewarded: true,          ← Flutter biết user có được thưởng không
    │   leveledUp: true,         ← Flutter biết có hiện hiệu ứng Level-Up không
    │   message: "Quest hoàn thành +10 EXP +5 Gold",
    │   user: {                  ← Flutter dùng data này cập nhật UI
    │     level: 5,
    │     exp: 15,
    │     exp_max: 220,
    │     hp: 180, hp_max: 180,
    │     energy: 90, energy_max: 140,
    │     gold: 55,
    │     character_stage: 1
    │   }
    │ })
    │
    ▼
Flutter nhận response → cập nhật giao diện
    │ Nếu leveledUp = true → hiện LevelUpOverlay (pháo hoa + Lottie)
    │ Nếu rewarded = true → hiện Snackbar "+10 EXP +5 Gold"
    │ Nếu rewarded = false → hiện Snackbar "Quest done nhưng không có thưởng"
```

---

## 4. HÀM UTILS ĐƯỢC GỌI Ở ĐÂU? (BẢN ĐỒ GỌI HÀM)

### 4.1. `gameLogic.js` — Ai gọi nó?

```
gameLogic.js
├── calculateExpMax(level)        ← Tính EXP cần để lên level tiếp
│   ├── questController.js dòng 4:   completeQuest() — khi user lên cấp
│   ├── adminController.js dòng 4:   addExp(), levelUp(), levelDown() — admin debug
│   └── cronjobs.js dòng 5:          runMidnightLogic() — khi giáng cấp do quest fail
│
├── getCharacterStage(level)      ← Tính phase nhân vật (1-5)
│   ├── questController.js:          completeQuest() — đổi ảnh nhân vật khi lên cấp
│   ├── adminController.js:          levelUp(), levelDown(), addExp()
│   └── cronjobs.js:                 runMidnightLogic() — thoái hóa nhân vật khi giáng cấp
│
├── getDifficultyStats(difficulty) ← Tra bảng E/C/S → energy_cost, exp_reward, gold_reward, hp_penalty
│   ├── questController.js:          createQuest() — gán trọng số khi tạo quest mới
│   └── questController.js:          updateQuest() — tính lại khi user đổi difficulty
│
├── calculateHpMax(level)         ← Tính HP tối đa = 100 + (lv-1) × 20
│   ├── questController.js:          completeQuest() — cập nhật hp_max khi lên cấp
│   ├── adminController.js:          levelUp(), levelDown(), addExp()
│   └── cronjobs.js:                 runMidnightLogic() — tính lại khi giáng cấp
│
└── calculateEnergyMax(level)     ← Tính Energy tối đa = 100 + (lv-1) × 10
    ├── questController.js:          completeQuest()
    ├── adminController.js:          levelUp(), levelDown(), addExp()
    └── cronjobs.js:                 runMidnightLogic()
```

**TẠI SAO tách ra file riêng?**  
→ Vì 3 file khác nhau (quest, admin, cronjob) đều cần dùng cùng 1 công thức.  
→ Nếu viết lại công thức trong mỗi file → sửa 1 chỗ quên sửa chỗ kia = bug.  
→ Tách ra `gameLogic.js` = sửa 1 lần, tất cả đều cập nhật.

### 4.2. `emailService.js` — Ai gọi nó?

```
emailService.js
├── generateOTP()                 ← Tạo mã 6 chữ số ngẫu nhiên (100000-999999)
│   └── authController.js:          register(), resendVerification(), forgotPassword()
│
├── sendVerificationEmail(email, code)  ← Gửi email xác thực (viền Cyan)
│   └── authController.js:          register(), resendVerification()
│
└── sendResetPasswordEmail(email, code) ← Gửi email reset mật khẩu (viền Đỏ)
    └── authController.js:          forgotPassword()
```

### 4.3. `cronjobs.js` — Ai gọi nó?

```
cronjobs.js
├── startCronJobs()              ← Đặt lịch cronjob
│   └── server.js dòng 49:          Gọi 1 lần duy nhất khi server khởi động
│
└── runMidnightLogic()           ← Logic nửa đêm (xem chi tiết bên dưới)
    ├── node-cron:                   Tự động gọi lúc 00:00 mỗi ngày
    └── adminController.js:          triggerCronjob() — admin ép chạy thủ công để test
```

### 4.4. `seedData.js` — Ai gọi nó?

```
seedData.js
└── seedShopItems()              ← Tạo 2 item shop mặc định
    └── server.js dòng 48:          Gọi 1 lần khi server khởi động, SAU KHI kết nối DB
```

---

## 5. LUỒNG CRONJOB NỬA ĐÊM (00:00)

```
node-cron kích hoạt lúc 00:00
    │
    ▼
★ BƯỚC 1: Tìm quest quá hạn
    │ Quest.find({ deadline < now, status = 'active' })
    │ Ví dụ: 3 quest quá hạn (2 của user A, 1 của user B)
    │
    ▼
★ BƯỚC 2: Đánh dấu tất cả = 'failed'
    │ Quest.updateMany({ _id: [q1, q2, q3] }, { status: 'failed' })
    │
    ▼
★ BƯỚC 3: Gom tổng HP phạt theo user
    │ user A: quest E (hp_penalty=10) + quest S (hp_penalty=30) → tổng = 40
    │ user B: quest C (hp_penalty=20) → tổng = 20
    │
    ▼
★ BƯỚC 4: Trừ HP từng user
    │
    │ === User A: HP 80 - 40 = 40 → HP > 0 → chỉ trừ HP, xong ===
    │
    │ === User B: HP 15 - 20 = -5 → HP <= 0 → NGUY HIỂM! ===
    │   │
    │   ├── user B có shield_count > 0?
    │   │   ├── CÓ → shield -= 1, hp = hp_max → THOÁT (không mất level)
    │   │   │   TẠI SAO? → Khiên là "bảo hiểm", đã mua = được bảo vệ
    │   │   │
    │   │   └── KHÔNG CÓ KHIÊN + level > 1 → GIÁNG CẤP:
    │   │       │ level -= 1
    │   │       │ gold = gold × 0.5 (mất 50% vàng)
    │   │       │ exp = 0 (reset EXP)
    │   │       │ exp_max = calculateExpMax(level)     ← GỌI gameLogic
    │   │       │ hp_max = calculateHpMax(level)       ← GỌI gameLogic
    │   │       │ energy_max = calculateEnergyMax(level) ← GỌI gameLogic
    │   │       │ character_stage = getCharacterStage(level) ← GỌI gameLogic
    │   │       │ hp = hp_max, energy = energy_max (hồi đầy)
    │   │       │ TẠI SAO hồi đầy? → Cho user cơ hội làm lại, không stuck
    │   │       │
    │   │       └── level = 1 và không có khiên? → hp = 1 (không giáng thêm)
    │   │           TẠI SAO? → Level 1 là mức thấp nhất, không thể xuống 0
    │   │
    │   └── user.save()
    │
    ▼
★ BƯỚC 5: Reset Energy cho TẤT CẢ user
    │ User.find({}) → duyệt từng user
    │ Nếu energy != energy_max → energy = energy_max
    │ TẠI SAO? → Mỗi ngày mới user được "nạp đầy năng lượng" để làm quest
    │
    ▼
Log: "🌙 Logic Midnight xong: 3 quest failed."
```

---

## 6. CẤU TRÚC MỖI MODEL (SCHEMA)

### User.js — "Tờ giấy khai sinh" của mỗi người chơi

```javascript
{
  // === THÔNG TIN TÀI KHOẢN ===
  email:         "test@gmail.com",     // Unique, dùng đăng nhập
  password_hash: "$2a$10$xYz...",      // Mật khẩu đã hash (bcrypt)
  username:      "NKDA",              // Tên hiển thị
  title:         "Shadow Soldier",     // Danh hiệu

  // === CHỈ SỐ THĂNG TIẾN ===
  level:           5,                  // Cấp độ (1-100)
  exp:             45,                 // EXP hiện tại
  exp_max:         220,                // EXP cần để lên cấp tiếp
  character_stage: 1,                  // Phase nhân vật (1-5)

  // === CHỈ SỐ SINH TỒN ===
  hp:         180,  hp_max:  180,      // Máu hiện tại / tối đa
  energy:     140,  energy_max: 140,   // Năng lượng hiện tại / tối đa
  gold:       55,                      // Tiền vàng
  shield_count: 3,                     // Số khiên bảo hộ

  // === STREAK ===
  streak_count: 7,                     // Số ngày liên tục
  streak_best:  14,                    // Kỷ lục streak
  last_quest_completed_date: "2026-06-09", // Ngày cuối hoàn thành quest

  // === XÁC THỰC EMAIL ===
  isVerified: true,                    // Đã xác thực chưa?
  verificationCode: null,              // Mã OTP (null = đã dùng)
  verificationExpires: null,           // Hạn OTP

  // === RESET MẬT KHẨU ===
  resetPasswordCode: null,             // Mã reset
  resetPasswordExpires: null,          // Hạn mã reset

  created_at: "2026-06-07T09:00:00Z"  // Ngày tạo tài khoản
}
```

### Quest.js
```javascript
{
  user_id:      "ObjectId(user)",      // Thuộc về user nào
  name:         "Học Flutter 2 tiếng", // Tên nhiệm vụ
  description:  "Chapter 5-6",        // Mô tả
  category:     "Study",              // Phân loại
  difficulty:   "C",                  // E / C / S
  energy_cost:  20,                   // ← Từ getDifficultyStats('C')
  exp_reward:   25,                   // ← Từ getDifficultyStats('C')
  gold_reward:  12,                   // ← Từ getDifficultyStats('C')
  hp_penalty:   20,                   // ← Từ getDifficultyStats('C')
  deadline:     "2026-06-09T23:59",   // Hạn chót
  status:       "active",             // active / completed / failed
  completed_at: null,                 // Thời điểm hoàn thành
  created_at:   "2026-06-09T10:00"    // Thời điểm tạo
}
```

---

## 7. CÁCH TẠO API MỚI (3 BƯỚC)

**Ví dụ: Thêm API "Đổi danh hiệu"**

**Bước 1:** Viết hàm xử lý trong controller (`controllers/userController.js`):
```javascript
const changeTitle = async (req, res) => {
  const { title } = req.body;       // Lấy title mới từ Flutter gửi lên
  const user = await User.findById(req.user._id); // req.user từ middleware
  user.title = title;
  await user.save();                 // Lưu vào DB
  res.json({ success: true, title: user.title }); // Trả về Flutter
};
module.exports = { getMe, changePassword, updateMe, changeTitle };
```

**Bước 2:** Gắn route trong `routes/userRoutes.js`:
```javascript
const { getMe, changePassword, updateMe, changeTitle } = require('../controllers/userController');
router.put('/title', changeTitle);  // PUT /api/users/title
```

**Bước 3 (ở Flutter):** Thêm method trong `api_service.dart`:
```dart
static Future<Response> changeTitle(String title) async {
  return await _dio.put('/users/title', data: {'title': title}, options: await _authHeader());
}
```

Route `/api/users/*` đã có `protect` middleware sẵn ở `server.js` → không cần thêm gì.

---

## 8. THƯ MỤC `services/` — TẠI SAO TRỐNG?

Hiện tại logic đủ đơn giản để viết thẳng trong controller. Khi app lớn lên, sẽ tách ra:

```
Hiện tại:  Route → Controller (xử lý mọi thứ)
Tương lai: Route → Controller → Service (logic phức tạp tách ra đây)
```

**Kế hoạch dùng services/:**
- `notificationService.js` — Push notification nhắc deadline
- `streakService.js` — Tính toán streak bonus phức tạp  
- `achievementService.js` — Kiểm tra điều kiện trao thành tựu
