# 📜 TASKQUEST — BẢN THIẾT KẾ TỔNG THỂ DỰ ÁN

---

## 1. TỔNG QUAN DỰ ÁN (PROJECT OVERVIEW)

| Mục | Chi tiết |
|-----|---------|
| **Tên dự án** | TaskQuest — Gamified To-do List & Productivity Tracker |
| **Mô tả** | Ứng dụng di động biến việc quản lý công việc (To-do list) thành trò chơi nhập vai (RPG) phong cách Solo Leveling. Người dùng tạo nhiệm vụ hàng ngày, hoàn thành để nhận EXP/Gold/Level Up, trễ hạn bị trừ HP và có thể bị giáng cấp. |
| **Mục tiêu** | Giải quyết căn bệnh trì hoãn, mất cân bằng thời gian bằng cơ chế thưởng - phạt rõ ràng |
| **Đối tượng** | Sinh viên, người đi làm muốn duy trì kỷ luật bản thân |
| **Phong cách** | "The System" — Solo Leveling (Dark UI, Neon Cyan, RPG Status Window) |
| **Nền tảng** | Mobile (Android/iOS) — Flutter |

---

## 2. PHONG CÁCH THIẾT KẾ (DESIGN STYLE)

### 2.1. Concept
Lấy cảm hứng từ giao diện "Hệ Thống" (The System) trong manhwa Solo Leveling: Nền đen tuyệt đối, viền phát sáng neon xanh cyan, chữ trắng trên nền tối, hào quang (glow/shadow) bao quanh các khung thông tin, tạo cảm giác đang sử dụng một hệ thống siêu nhiên.

### 2.2. Bảng Mã Màu (Color Palette)

Toàn bộ mã màu được quản lý tập trung trong file `system_colors.dart`. Không sử dụng `Colors.xxx` hoặc `Color(0xHEX)` trực tiếp trong code UI.

#### Nền & Viền
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `background` | `#000000` | Nền app — đen tuyệt đối |
| `panelBg` | `#0A0A14` | Nền card/panel — đen xanh đậm |
| `neonCyan` | `#00E5FF` | Màu chủ đạo — viền, tiêu đề, hào quang |
| `neonCyanDim` | `#4000E5FF` | Cyan mờ 25% opacity — viền phụ |

#### Thanh Stat
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `hpRed` | `#FF1744` | Thanh sinh lực (HP) — đỏ neon |
| `energyCyan` | `#00E5FF` | Thanh năng lượng (Energy) — cyan |
| `expWhite` | `#FFFFFF` | Thanh kinh nghiệm (EXP) — trắng |
| `goldYellow` | `#FFD740` | Tiền vàng (Gold) — vàng neon |

#### Nhãn Độ Khó
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `rankEasy` | `#00E676` | Nhãn độ khó E (Dễ) — xanh lá neon |
| `rankMedium` | `#FFC400` | Nhãn độ khó C (Vừa) — vàng amber |
| `rankHard` | `#FF1744` | Nhãn độ khó S (Khó) — đỏ neon |

#### Text & Nút
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `textPrimary` | `#FFFFFF` | Chữ chính — trắng |
| `textSecondary` | `#666680` | Chữ phụ — xám xanh |
| `buttonDisabled` | `#333340` | Nút không hoạt động — xám tối |

#### Trạng Thái (Status)
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `success` | `#4CAF50` | Xanh lá — hành động thành công |
| `error` | `#FF5252` | Đỏ — lỗi, cảnh báo |
| `action` | `#2196F3` | Xanh dương — nút hành động |
| `warning` | `#FFAB40` | Cam — cảnh báo nhẹ |

#### Hào quang Nhân vật (Character Phase Aura)
| Tên | Mã HEX | Dùng cho |
|-----|--------|----------|
| `phase1Glow` | `#4488FF` | Phase 1 — Xanh thép |
| `phase2Glow` | `#9933FF` | Phase 2 — Tím ma quỷ |
| `phase3Glow` | `#FFFFFF` | Phase 3 — Trắng thánh |
| `phase4Glow` | `#FF4444` | Phase 4 — Đỏ quỷ |
| `phase5Glow` | `#FFD700` | Phase 5 — Vàng hoàng kim |
| `phase2Shadow` | `#6600CC` | Phase 2 Shadow — Tím đậm |
| `phase3Shadow` | `#CCBB88` | Phase 3 Shadow — Vàng cổ |
| `phase4Shadow` | `#FF8800` | Phase 4 Shadow — Cam lửa |
| `phase5Shadow` | `#FFAA00` | Phase 5 Shadow — Vàng cam |
| `pedestalBase` | `#050510` | Bệ đứng nhân vật |

### 2.3. Typography (Font chữ)

| Font | Dùng cho |
|------|----------|
| **MaterialTheories-1** (.otf) | Tiêu đề lớn, logo "TASKQUEST" |
| **MaterialTheories-2** (.ttf) | Tiêu đề phụ |
| **SVN-Agency** (.ttf + Bold) | Nội dung, label, chữ trong các panel |
| **Mặc định Flutter** | Fallback cho body text |

### 2.4. Hiệu ứng đặc trưng

- **Glow (Hào quang):** Mọi viền và text quan trọng đều có `BoxShadow` hoặc `Shadow` với màu `neonCyan`, `blurRadius: 6-12`, tạo hiệu ứng phát sáng.
- **Ảnh nền:** Mỗi screen dùng ảnh nền riêng (PNG) phủ toàn màn hình qua `Stack`, có `ColorFilter.mode` để làm tối nền giúp nội dung nổi bật.
- **Viền vát chéo:** Một số ô nhập liệu dùng `BeveledRectangleBorder` để tạo cảm giác khoa học viễn tưởng.
- **Lottie Animation:** Hiệu ứng Level-Up sử dụng Lottie JSON cho animation mượt mà, kết hợp particle explosion và shockwave ring tự custom.

---

## 3. HỆ THỐNG NHÂN VẬT (CHARACTER SYSTEM)

### 3.1. Thuộc tính nhân vật (Hero Stats)

| Thuộc tính | Giá trị mặc định | Mô tả |
|-----------|------------------|-------|
| **Level** | 1 (Max: **100**) | Cấp độ nhân vật, giới hạn tối đa 100 |
| **EXP** | 0 / 100 | Kinh nghiệm. Đầy thanh → Level Up |
| **HP** | 100 / 100 | Sinh lực. Không tự hồi. HP=0 → nguy hiểm |
| **Energy** | 100 / 100 | Năng lượng. Reset mỗi ngày 00:00 |
| **Gold** | 0 | Tiền vàng. Kiếm từ quest, tiêu trong Shop |
| **Shield** | 3 | Khiên bảo hộ. Chặn giáng cấp khi HP=0 |
| **Title** | "Shadow Soldier" | Danh hiệu (thay đổi theo level) |

### 3.2. Cơ chế Level Up (Thăng cấp)

**Level Cap: 100** — Khi đạt level 100, nhân vật đạt trạng thái Max và không tăng thêm kinh nghiệm.

**Công thức EXP cần cho mỗi level (3 giai đoạn):**

| Giai đoạn | Level | Công thức | EXP cần | Mô tả |
|-----------|-------|-----------|---------|-------|
| **Giai đoạn 1** | 1 – 30 | `100 + (level - 1) × 30` | 100 → 970 | Lên cấp nhanh, làm quen game |
| **Giai đoạn 2** | 31 – 70 | `970 + (level - 30) × 15` | 985 → 1570 | Tăng chậm lại, cần nỗ lực |
| **Giai đoạn 3** | 71 – 100 | Cố định `1600` | 1600 | Soft Cap — gian nan, chỉ cho người kiên trì |

**Khi Level Up:**
- `level += 1`
- `exp = 0` (reset EXP)
- `hp_max = 100 + (level - 1) × 20` (tính lại HP tối đa)
- `energy_max = 100 + (level - 1) × 10` (tính lại Energy tối đa)
- `hp = hp_max` và `energy = energy_max` (hồi đầy — phần thưởng lên level)
- Cập nhật `character_stage` nếu đạt mốc tiến hóa
- **Hiệu ứng Level-Up Premium:** Full-screen overlay với Lottie animation, particle explosion, shockwave ring

### 3.3. Cơ chế Level Down (Giáng cấp)

**Điều kiện:** HP giảm về 0 (do quest trễ hạn liên tục).

**Xử lý khi HP = 0:**
1. Kiểm tra `shield_count > 0`?
   - **CÓ Khiên** → `shield_count -= 1`, `hp = hp_max`. KHÔNG mất level.
   - **KHÔNG CÓ Khiên** → GIÁNG CẤP:
     - `level -= 1`
     - `gold = gold × 0.7` (mất 30% vàng)
     - `hp = hp_max` (hồi đầy HP)
     - Cập nhật `character_stage` (có thể thoái hóa nhân vật)

### 3.4. Tiến hóa nhân vật (Character Evolution) — 5 Giai đoạn

Hình dạng nhân vật thay đổi theo mốc Level, mỗi phase có aura (hào quang) riêng:

| Stage | Level | Tên gọi | File ảnh | Aura Glow | Aura Shadow |
|-------|-------|---------|----------|-----------|-------------|
| 1 | 1 – 9 | Tân Binh | `phase-1.png` | Xanh thép `#4488FF` | Cyan `#00E5FF` |
| 2 | 10 – 29 | Chiến Binh | `phase-2.png` | Tím ma quỷ `#9933FF` | Tím đậm `#6600CC` |
| 3 | 30 – 49 | Hiệp Sĩ | `phase-3.png` | Trắng thánh `#FFFFFF` | Vàng cổ `#CCBB88` |
| 4 | 50 – 79 | Tướng Quân | `phase-4.png` | Đỏ quỷ `#FF4444` | Cam lửa `#FF8800` |
| 5 | 80 – 100 | Shadow Monarch | *(Chưa có ảnh)* | Vàng hoàng kim `#FFD700` | Vàng cam `#FFAA00` |

**Lộ trình nâng cấp nhân vật (tương lai):**
- Hiện tại: Ảnh PNG tĩnh (4/5 phase có ảnh)
- Giai đoạn 2: GIF pixel art (có chuyển động idle/attack/hurt)
- Giai đoạn 3: Rive 2D animation hoặc 3D model (.glb)

---

## 4. HỆ THỐNG NHIỆM VỤ (QUEST SYSTEM)

### 4.1. Tạo Quest

Người dùng tự tạo quest với các thông tin:
- **Tên nhiệm vụ** (Quest Name)
- **Mô tả** (Description)
- **Phân loại** (Category): Study / Exercise / Work / Other
- **Độ khó** (Difficulty): E (Dễ) / C (Vừa) / S (Khó)
- **Hạn chót** (Deadline): Ngày giờ cụ thể

### 4.2. Chỉnh sửa Quest

Người dùng có thể chỉnh sửa quest đang active:
- Sửa tên, mô tả, phân loại
- Thay đổi độ khó
- Đổi hạn chót (Deadline)

### 4.3. Bảng Trọng Số (Backend tự áp dụng theo độ khó)

| Độ khó | Ký hiệu | Energy tốn | EXP nhận | Gold nhận | HP phạt (trễ hạn) |
|--------|---------|-----------|----------|-----------|-------------------|
| Dễ | E (Easy) | 10 | 10 | 5 | -10 |
| Vừa | C (Medium) | 20 | 25 | 12 | -20 |
| Khó | S (Hard) | 30 | 45 | 25 | -30 |

> Quest khó thưởng cao hơn tỷ lệ thuận so với rủi ro → khuyến khích người dùng thử thách bản thân.

### 4.4. Hoàn thành Quest

Khi user bấm "Hoàn thành" (vuốt phải trên quest card):
1. Kiểm tra Energy:
   - **CÒN Energy** → Trừ `energy_cost`, cộng `exp_reward` và `gold_reward`.
   - **HẾT Energy** → Vẫn đánh dấu hoàn thành nhưng **KHÔNG nhận EXP/Gold** (chống spam).
2. Chuyển quest status thành `completed`.
3. Kiểm tra Level Up nếu `exp >= exp_max`.

### 4.5. Quest thất bại (Trễ hạn)

Xử lý bởi Cronjob lúc 00:00:
- Quest có `deadline < now()` và status = `active` → chuyển thành `failed`.
- Trừ HP user theo `hp_penalty` của quest.
- Kiểm tra HP = 0 → xử lý giáng cấp (xem mục 3.3).

---

## 5. HỆ THỐNG STREAK (CHUỖI NGÀY LIÊN TỤC)

### 5.1. Cách hoạt động

- Mỗi ngày user hoàn thành **ít nhất 1 quest** → `streak_count += 1`.
- Nếu 1 ngày **KHÔNG hoàn thành quest nào** → `streak_count = 0` (reset về 0).

### 5.2. Streak Bonus

| Mốc Streak | Bonus EXP | Thưởng Gold miễn phí |
|-----------|-----------|---------------------|
| 3 ngày liên tục | +10% EXP | — |
| 7 ngày liên tục | +20% EXP | +10 Gold |
| 14 ngày liên tục | +30% EXP | +25 Gold |
| 30 ngày liên tục | +50% EXP | +50 Gold + Danh hiệu đặc biệt |

> Bonus EXP áp dụng lên mỗi quest hoàn thành trong ngày đó. Ví dụ: streak 7 ngày + hoàn thành quest C → EXP = 25 × 1.2 = 30 EXP.

---

## 6. CỬA HÀNG SINH TỒN (ITEM SHOP)

| Vật phẩm | Giá | Tác dụng | Mô tả |
|---------|-----|---------|-------|
| **Bình Máu** (Health Potion) | 50 Gold | Hồi 20 HP (không vượt hp_max) | Dành cho người lười muốn chuộc lỗi |
| **Khiên Bảo Hộ** (Shield Protection) | 150 Gold | +1 shield_count | Khi HP=0, dùng 1 Khiên thay vì mất Level |

Giao diện Shop đã hoàn thành: Hiển thị danh sách vật phẩm + Kho đồ (Inventory) + nút MUA/SỬ DỤNG + số Gold hiện tại.

---

## 7. CÁC MÀN HÌNH (SCREENS)

App gồm **10 màn hình**, tất cả đã hoàn thành UI:

### 7.1. Login Screen (Màn hình Đăng nhập) ✅

```
┌─────────────────────────────────────────┐
│ Stack (Ảnh nền login_bg + làm tối)      │
│                                         │
│  ┌─── Column (căn giữa, padding) ────┐ │
│  │                                    │ │
│  │  Text "TASKQUEST"                  │ │  ← Logo, font MaterialTheories
│  │  Text "[ SYSTEM ACTIVATED ]"       │ │  ← Subtitle, neonCyan
│  │                                    │ │
│  │  ┌── Container (viền vát) ──────┐ │ │
│  │  │  TextField: Email             │ │ │  ← BeveledRectangleBorder
│  │  └──────────────────────────────┘ │ │
│  │  ┌── Container (viền vát) ──────┐ │ │
│  │  │  TextField: Mật khẩu         │ │ │  ← obscureText: true
│  │  └──────────────────────────────┘ │ │
│  │                                    │ │
│  │  ┌── ElevatedButton ─────────────┐│ │
│  │  │       ĐĂNG NHẬP               ││ │  ← Nền neonCyan, chữ đen
│  │  └────────────────────────────────┘│ │
│  │                                    │ │
│  │  RichText: "Chưa có? Đăng ký"    │ │  ← Link sang Register
│  │  RichText: "Quên mật khẩu?"      │ │  ← Link sang Forgot Password
│  └────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### 7.2. Register Screen (Màn hình Đăng ký) ✅

Bố cục tương tự Login, nhưng thêm:
- TextField: Tên hiển thị (Username)
- TextField: Nhập lại mật khẩu (Confirm Password)
- Hệ thống xác minh Email OTP
- Nút "ĐĂNG KÝ" thay cho "ĐĂNG NHẬP"
- Link "Đã có tài khoản? Đăng nhập" ở dưới

### 7.3. Forgot Password Screen (Quên mật khẩu) ✅

- Nhập Email để nhận mã OTP
- Nhập mật khẩu mới + xác nhận
- Giao diện phong cách System Window

### 7.4. Dashboard Screen (Màn hình chính) ✅

```
┌─────────────────────────────────────────┐
│ Stack (Ảnh nền dashboard_bg + làm tối)  │
│                                         │
│  ┌─── HEADER (Row) ─────────────────┐  │
│  │ 👤 NKDA  [LV.99]       30 🪙    │  │  ← Avatar + Tên + Level + Gold
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── STAT BARS (Column) ────────────┐  │
│  │  HP   ████████████░░░  2060/2060  │  │  ← hpRed
│  │  EN   ██████░░░░░░░░░  1080/1080  │  │  ← energyCyan
│  │  EXP  ████░░░░░░░░░░░  0/1600     │  │  ← expWhite
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── NHÂN VẬT (CharacterDisplay) ──┐  │
│  │   [phase-X.png + Aura glow]      │  │  ← Đổi ảnh + hào quang theo stage
│  └───────────────────────────────────┘  │
│                                         │
│  Text "DAILY QUESTS (N)"               │
│  ┌─── Slidable Quest Card 1 ────────┐  │
│  │ ◀ Delete │ [E] Học Flutter │ ✅ ▶ │  │  ← Vuốt trái: Xóa/Sửa
│  └───────────────────────────────────┘  │     Vuốt phải: Hoàn thành
│  ┌─── Slidable Quest Card 2 ────────┐  │
│  │ ◀ Delete │ [S] Đồ án     │ ✅ ▶ │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── Bottom Nav (4 tabs) ──────────┐  │
│  │  ⚡ Dashboard │ 📋 Quest │       │  │
│  │  🏪 Shop     │ 👤 Profile       │  │
│  └───────────────────────────────────┘  │
│                                    [+]  │  ← FAB tạo Quest (ẩn ở Profile)
└─────────────────────────────────────────┘
```

### 7.5. Quest Screen (Màn hình Quest + Lịch) ✅

```
┌─────────────────────────────────────────┐
│                                         │
│  ┌─── Horizontal Week Calendar ─────┐  │
│  │  T2  T3  T4  [T5]  T6  T7  CN   │  │  ← Bấm ngày → mở Full Calendar
│  └───────────────────────────────────┘  │
│                                    [📜] │  ← Icon: Mở Lịch sử Quest
│                                         │
│  ┌─── ACTIVE QUESTS ────────────────┐  │
│  │  Danh sách quest đang làm        │  │  ← Slidable cards
│  │  (Không lọc theo ngày)           │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ── Full Calendar Modal (popup) ──      │
│  │ ◀  Tháng 6, 2026  ▶              │  │
│  │ T2 T3 T4 T5 T6 T7 CN            │  │
│  │  1  2  3  4  5  6  7             │  │  ← Chấm vàng = ngày có quest
│  │  8  9 10 11 12 13 14             │  │
│  │ ...                               │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ── Quest History Modal (popup) ──      │
│  │  ✅ Hoàn thành: Quest A          │  │
│  │  💀 Thất bại: Quest B            │  │  ← Lọc theo ngày chọn
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

### 7.6. Create Task Screen (Màn hình Tạo nhiệm vụ) ✅

```
┌─────────────────────────────────────────┐
│ Stack (Ảnh nền + làm tối)               │
│                                         │
│  Text "[ QUEST CREATION ]"              │  ← Tiêu đề căn giữa, neonCyan
│                                         │
│  Text "QUEST NAME"                      │  ← Label phát sáng
│  ┌── Container (viền vát + glow) ────┐  │
│  │  TextField: Nhập tên quest         │  │
│  └───────────────────────────────────┘  │
│                                         │
│  Text "DESCRIPTION"                     │
│  ┌── Container (viền vát + glow) ────┐  │
│  │  TextField: Nhập mô tả (multiline)│  │
│  └───────────────────────────────────┘  │
│                                         │
│  Text "DIFFICULTY RANK"                 │
│  ┌─── Row (3 ô rank) ───────────────┐  │
│  │ ┌──E──┐  ┌──C──┐  ┌──S──┐       │  │
│  │ │Easy │  │Med  │  │Hard │       │  │  ← Viền xanh/vàng/đỏ + glow
│  │ │-10EN│  │-20EN│  │-30EN│       │  │  ← Thông tin cost/reward
│  │ └─────┘  └─────┘  └─────┘       │  │
│  └───────────────────────────────────┘  │
│                                         │
│  Text "DEADLINE"                        │
│  ┌── DatePicker ────────────────────┐  │
│  │  2026-06-09 15:00                 │  │  ← Bộ chọn ngày giờ
│  └───────────────────────────────────┘  │
│                                         │
│  ┌── ElevatedButton ────────────────┐  │
│  │       CREATE QUEST                │  │  ← Nền neonCyan, chữ đen
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

### 7.7. Edit Quest Screen (Màn hình Chỉnh sửa nhiệm vụ) ✅

Bố cục tương tự Create Task, nhưng:
- Load dữ liệu quest hiện tại vào form
- Nút "UPDATE QUEST" thay cho "CREATE QUEST"
- Truy cập từ Dashboard bằng cách vuốt trái quest card → chọn Edit

### 7.8. Shop Screen (Cửa hàng) ✅

```
┌─────────────────────────────────────────┐
│  ┌─── HEADER ───────────────────────┐  │
│  │  🏪 SURVIVAL SHOP     150 🪙     │  │  ← Tên shop + Gold hiện tại
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── Tab Bar ──────────────────────┐  │
│  │  [Shop]    [Inventory]            │  │  ← Chuyển giữa Shop / Kho đồ
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── Item Card (Shop) ────────────┐   │
│  │  🩸 Health Potion                │   │
│  │  Hồi 20 HP         50🪙  [BUY] │   │
│  └──────────────────────────────────┘   │
│  ┌─── Item Card (Shop) ────────────┐   │
│  │  🛡️ Shield Protection           │   │
│  │  +1 Shield         150🪙  [BUY] │   │
│  └──────────────────────────────────┘   │
│                                         │
│  ┌─── Item Card (Inventory) ───────┐   │
│  │  🩸 Health Potion  x3    [USE]  │   │  ← Kho đồ đã mua
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

### 7.9. Profile Screen (Màn hình Hồ sơ) ✅

```
┌─────────────────────────────────────────┐
│ Stack (Ảnh nền + làm tối)               │
│                                         │
│  ┌─── Row (Avatar + Thông tin) ──────┐  │
│  │  ┌────┐  NKDA                     │  │
│  │  │ 👤 │  SHADOW MONARCH           │  │  ← CircleAvatar + viền glow
│  │  └────┘  [LV. 99]                │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── Container (Stats Panel) ───────┐  │
│  │  [ STATUS ]                        │  │  ← Tiêu đề neonCyan
│  │  ┌── Cột trái ─┬── Cột phải ──┐  │  │
│  │  │ STR 12 ████ │ AGI 8  ███   │  │  │
│  │  │ INT 15 █████│ VIT 10 ████  │  │  │
│  │  │ LUK 5  ██   │ DEF 7  ███   │  │  │
│  │  └─────────────┴──────────────┘  │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ┌─── Container (Vital Signs) ───────┐  │
│  │  [ VITAL SIGNS ]                   │  │
│  │  HP     ████████░░░  2060/2060    │  │
│  │  ENERGY ██████░░░░░  1080/1080    │  │
│  │  EXP    ████░░░░░░░  0/1600       │  │
│  └───────────────────────────────────┘  │
│                                         │
│  Text "ACHIEVEMENTS"                    │
│  ┌─── Row (3 badges) ───────────────┐  │
│  │  ⭐ First   ⚡ Speed   🛡️ Surv  │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ┌── ElevatedButton (Đỏ) ──────────┐  │
│  │         ĐĂNG XUẤT                 │  │  ← Nền đỏ tối, viền đỏ
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

### 7.10. Level-Up Overlay (Hiệu ứng Lên cấp) ✅

Không phải screen riêng — là overlay phủ full-screen khi người dùng lên cấp:

```
┌─────────────────────────────────────────┐
│ ████████ Full Black Overlay █████████   │  ← Fade-in 600ms
│                                         │
│      ╔═══ Shockwave Ring ═══╗          │  ← Vòng sáng vàng bung ra
│      ║                       ║          │
│      ║   ✦ ✦ ✦ Particles ✦ ✦ ✦ ║      │  ← 60 hạt particle
│      ║                       ║          │
│      ║  ┌── Lottie JSON ──┐ ║          │  ← Animation confetti
│      ║  │                  │ ║          │
│      ║  │    ⬆ (icon)     │ ║          │
│      ║  │  LEVEL UP!      │ ║          │  ← Glow pulse vàng
│      ║  │  [ LEVEL 99 ]   │ ║          │  ← Elastic bounce zoom
│      ║  │                  │ ║          │
│      ║  │ MAX HP    ↑ 2060│ ║          │  ← Stat row đỏ
│      ║  │ MAX EN    ↑ 1080│ ║          │  ← Stat row cyan
│      ║  │                  │ ║          │
│      ║  │  [ AWESOME! ]   │ ║          │  ← Gradient button vàng
│      ║  └──────────────────┘ ║          │
│      ╚═══════════════════════╝          │
│                                         │  ← Tự đóng sau 6 giây
└─────────────────────────────────────────┘
```

---

## 8. NAVIGATION (ĐIỀU HƯỚNG)

### 8.1. Bottom Navigation Bar (4 Tabs)

| Tab | Icon | Screen | FAB (+) |
|-----|------|--------|---------|
| Dashboard | ⚡ | Dashboard chính, quest list, nhân vật | ✅ Hiện |
| Quest | 📋 | Lịch + Quest đang làm + Lịch sử | ✅ Hiện |
| Shop | 🏪 | Cửa hàng + Kho đồ | ✅ Hiện |
| Profile | 👤 | Hồ sơ cá nhân + Stats | ❌ Ẩn |

### 8.2. Floating Action Button (FAB)

- Nút `+` nổi ở góc phải dưới
- Hiện xuyên suốt Dashboard, Quest, Shop
- **Tự động ẩn** khi ở tab Profile
- Bấm vào → mở Create Task Screen

---

## 9. CRONJOB — TIẾN TRÌNH NỬA ĐÊM (00:00)

Server Node.js tự động kích hoạt lúc 00h00 mỗi ngày:

1. **Quét quest trễ hạn:** Tìm tất cả quest có `deadline < now()` và `status = active` → đổi thành `failed` → trừ HP user theo `hp_penalty`.
2. **Kiểm tra giáng cấp:** Nếu HP ≤ 0 → kiểm tra Khiên → giáng cấp hoặc dùng Khiên.
3. **Kiểm tra Streak:** Nếu hôm qua user không hoàn thành quest nào → `streak_count = 0`.
4. **Reset Energy:** `energy = energy_max` cho tất cả user.

---

## 10. CÔNG NGHỆ SỬ DỤNG (TECH STACK)

| Thành phần | Công nghệ | Mô tả |
|-----------|-----------|-------|
| **Frontend** | Flutter (Dart) | Ứng dụng di động cross-platform |
| **Backend** | Node.js + Express (JavaScript) | REST API Server, kiến trúc MVC |
| **Database** | MongoDB Atlas (Cloud NoSQL) | Lưu trữ dữ liệu trên cloud, đồng bộ |
| **Auth** | JWT (JSON Web Token) + bcrypt | Xác thực người dùng + mã hóa mật khẩu |
| **Cronjob** | node-cron | Tiến trình chạy tự động lúc 00:00 |
| **HTTP Client** | Dio (Flutter) | Frontend gọi API đến Backend |
| **Animation** | Lottie (`lottie: ^3.3.x`) | Hiệu ứng Level-Up từ LottieFiles.com |
| **Slide Actions** | flutter_slidable | Vuốt trái/phải trên quest card |
| **State Management** | setState (hiện tại) / BLoC (dự kiến) | Quản lý trạng thái app |

---

## 11. CẤU TRÚC THƯ MỤC DỰ ÁN

```
TaskQuest/
├── readme.md                    ← File này
├── DATABASE_DESIGN.md           ← Thiết kế Database chi tiết
├── BACKEND_TASKS.md             ← Checklist công việc Backend
├── TUTOR_GUIDE.md               ← Hướng dẫn gia sư A.I
│
├── frontend/                    ← Ứng dụng Flutter
│   ├── pubspec.yaml             ← Dependencies (lottie, dio, flutter_slidable...)
│   ├── lib/
│   │   ├── main.dart                            ← Entry point
│   │   ├── core/
│   │   │   ├── theme/
│   │   │   │   └── system_colors.dart           ← ★ Bảng mã màu tập trung
│   │   │   └── utils/
│   │   │       └── snackbar_helper.dart          ← Helper hiển thị thông báo
│   │   ├── data/
│   │   │   └── api_service.dart                  ← HTTP Client (Dio) gọi API
│   │   ├── domain/                               ← Business logic (dự kiến)
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── login_screens.dart             ← Đăng nhập
│   │       │   ├── Register_screens.dart          ← Đăng ký + OTP
│   │       │   ├── Forgot_password_screens.dart   ← Quên mật khẩu
│   │       │   ├── main_shell.dart                ← Bottom Nav + FAB controller
│   │       │   ├── Dashboard_screens.dart         ← Màn hình chính + Quest list
│   │       │   ├── Quest_calendar_screens.dart    ← Lịch + Quest đang làm + Lịch sử
│   │       │   ├── Create_task_screens.dart        ← Tạo quest mới
│   │       │   ├── Edit_quest_screens.dart         ← Chỉnh sửa quest
│   │       │   ├── Shop_screens.dart              ← Cửa hàng + Kho đồ
│   │       │   └── Profile_screens.dart           ← Hồ sơ cá nhân
│   │       └── widgets/
│   │           ├── character_display.dart          ← Widget nhân vật + aura 5 phase
│   │           ├── level_up_overlay.dart           ← ★ Hiệu ứng Level-Up (Lottie + Particles)
│   │           └── System_card.dart               ← Card widget tái sử dụng
│   └── assets/
│       ├── Design/                        ← Ảnh nền (login_bg, dashboard_bg)
│       ├── Character/                     ← Ảnh nhân vật (phase-1 → phase-4.png)
│       ├── Fonts/                         ← Font chữ (MaterialTheories, SVN-Agency)
│       └── lottie/                        ← ★ File Lottie JSON animation
│
└── Backend/                     ← API Server Node.js
    ├── server.js                ← Entry point + Express config
    ├── .env                     ← Biến môi trường (MongoDB URI, JWT Secret)
    ├── package.json             ← Dependencies
    ├── prisma/                  ← Prisma config (nếu dùng)
    └── src/
        ├── config/
        │   └── db.js            ← Kết nối MongoDB
        ├── models/
        │   ├── User.js          ← Schema User (stats, level, hp, energy, gold...)
        │   ├── Quest.js         ← Schema Quest (name, difficulty, deadline, status...)
        │   ├── ShopItem.js      ← Schema vật phẩm shop
        │   └── Inventory.js     ← Schema kho đồ user
        ├── controllers/
        │   ├── authController.js    ← Đăng ký, Đăng nhập, OTP, Quên MK
        │   ├── questController.js   ← CRUD Quest + Complete logic
        │   ├── userController.js    ← Lấy/Cập nhật thông tin user
        │   ├── shopController.js    ← Mua/Sử dụng item
        │   └── adminController.js   ← Admin tools (buff/nerf stats)
        ├── routes/
        │   ├── authRoutes.js
        │   ├── questRoutes.js
        │   ├── userRoutes.js
        │   ├── shopRoutes.js
        │   └── adminRoutes.js
        ├── middleware/
        │   └── authMiddleware.js    ← JWT verification
        ├── services/                ← Service layer (email, v.v.)
        └── utils/
            ├── gameLogic.js         ← ★ Công thức EXP/HP/Energy/Stage
            └── cronjobs.js          ← Cronjob 00:00 (quest fail, reset energy)
```

---

## 12. DATABASE — TÓM TẮT COLLECTIONS

| Collection | Số trường chính | Mô tả |
|-----------|----------------|-------|
| `users` | ~18 | Tài khoản + chỉ số nhân vật (HP, Energy, Level, Gold, Shield, Streak...) |
| `quests` | ~13 | Nhiệm vụ (name, difficulty, deadline, status, rewards...) |
| `shop_items` | ~7 | Vật phẩm bán trong shop (name, price, effect) |
| `user_inventory` | ~5 | Kho đồ user đã mua (item_id, quantity) |
| `achievements` | ~5 | Thành tựu — dành cho tương lai |

> Chi tiết đầy đủ: Xem file `DATABASE_DESIGN.md`

---

## 13. DANH SÁCH API ENDPOINTS

| # | Method | Endpoint | Chức năng |
|---|--------|----------|-----------|
| 1 | POST | `/api/auth/register` | Đăng ký tài khoản mới |
| 2 | POST | `/api/auth/login` | Đăng nhập, trả về JWT Token |
| 3 | POST | `/api/auth/logout` | Đăng xuất |
| 4 | POST | `/api/auth/verify-otp` | Xác minh mã OTP email |
| 5 | POST | `/api/auth/resend-otp` | Gửi lại mã OTP |
| 6 | POST | `/api/auth/forgot-password` | Yêu cầu reset mật khẩu |
| 7 | POST | `/api/auth/reset-password` | Đặt lại mật khẩu bằng OTP |
| 8 | GET | `/api/users/me` | Lấy thông tin user hiện tại |
| 9 | GET | `/api/quests` | Lấy danh sách quest của user |
| 10 | POST | `/api/quests` | Tạo quest mới |
| 11 | PUT | `/api/quests/:id` | Chỉnh sửa quest |
| 12 | DELETE | `/api/quests/:id` | Xóa quest |
| 13 | POST | `/api/quests/:id/complete` | Hoàn thành quest (core game logic) |
| 14 | GET | `/api/shop/items` | Lấy danh sách item shop |
| 15 | POST | `/api/shop/buy/:itemId` | Mua item (trừ Gold) |
| 16 | POST | `/api/shop/use/:itemId` | Sử dụng item (hồi HP / thêm Khiên) |
| 17 | POST | `/api/admin/buff` | Admin: Buff stats cho user |
| 18 | POST | `/api/admin/nerf` | Admin: Nerf stats cho user |

---

## 14. TÍNH NĂNG ĐÃ HOÀN THÀNH vs. DỰ KIẾN

### ✅ Đã hoàn thành
- [x] Đăng nhập / Đăng ký / OTP Email / Quên mật khẩu
- [x] Dashboard với nhân vật + stat bars + quest list
- [x] Tạo / Sửa / Xóa quest (CRUD đầy đủ)
- [x] Hoàn thành quest (vuốt phải) → nhận EXP/Gold
- [x] Level Up với hiệu ứng Lottie + Particle premium
- [x] Level Cap 100, công thức EXP 3 giai đoạn
- [x] Tiến hóa nhân vật 5 Phase (Aura Glow & Shadow riêng)
- [x] Shop mua/sử dụng vật phẩm (Bình Máu, Khiên)
- [x] Lịch Google Calendar style + Lịch sử quest
- [x] Giáng cấp khi HP=0 (Shield bảo vệ)
- [x] Cronjob 00:00 (quest fail, reset energy)
- [x] Hệ thống màu tập trung (SystemColors)
- [x] Bottom Navigation 4 tabs + FAB thông minh
- [x] Admin tools (buff/nerf)

### ⬜ Dự kiến tương lai
- [ ] Ảnh nhân vật Phase 5 (Shadow Monarch)
- [ ] Hệ thống Danh hiệu / Title theo level
- [ ] Achievement Badges chi tiết
- [ ] Thông báo nhắc nhở trước deadline (Local Notification)
- [ ] Streak Bonus (EXP + Gold thưởng chuỗi ngày)
- [ ] Social features (bảng xếp hạng, thách đấu bạn bè)
- [ ] Animation nhân vật (GIF/Rive thay PNG tĩnh)
- [ ] Tích hợp Calendar với sự kiện ngoài
- [ ] Dark/Light theme toggle