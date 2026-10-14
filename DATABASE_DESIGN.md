# 🗄️ TASKQUEST — THIẾT KẾ DATABASE (MongoDB)

> **File này mô tả toàn bộ cấu trúc dữ liệu của TaskQuest.**
> Dùng MongoDB Atlas (NoSQL). Mỗi "bảng" trong SQL = 1 "Collection" trong MongoDB.
> Mỗi "dòng" trong SQL = 1 "Document" (JSON object) trong MongoDB.

---

## TỔNG QUAN: 5 COLLECTIONS

```
┌──────────────────────────────────────────────────────┐
│                    TASKQUEST DB                      │
├──────────────┬───────────────────────────────────────┤
│  Collection  │  Mô tả                               │
├──────────────┼───────────────────────────────────────┤
│  users       │  Tài khoản + chỉ số nhân vật         │
│  quests      │  Nhiệm vụ do user tạo                │
│  shop_items  │  Danh sách vật phẩm bán trong shop   │
│  user_inventory │  Kho đồ user đã mua               │
│  achievements│  Thành tựu (Dành cho tương lai)       │
└──────────────┴───────────────────────────────────────┘
```

> **Ghi chú:** `user_stats` (STR/AGI/INT...) tạm thời KHÔNG tạo collection riêng.
> Sẽ bổ sung trong tương lai khi cần. Hiện tại chỉ tập trung vào cơ chế lõi.

---

## COLLECTION 1: `users`

> Lưu tài khoản đăng nhập + toàn bộ chỉ số nhân vật.
> Tham chiếu: readme.md — Phần A (Hero Stats)

```json
{
  "_id": "ObjectId (MongoDB tự tạo)",

  // === THÔNG TIN TÀI KHOẢN ===
  "email": "nkda@gmail.com",          // Email đăng nhập (unique, không trùng)
  "password_hash": "abc123xyz...",     // Mật khẩu ĐÃ MÃ HÓA (không bao giờ lưu thô!)
  "username": "NKDA",                 // Tên hiển thị
  "title": "Shadow Soldier",          // Danh hiệu

  // === CHỈ SỐ NHÂN VẬT (Hero Stats - theo readme.md) ===
  "level": 1,                         // Cấp độ (bắt đầu từ 1)
  "exp": 0,                           // EXP hiện tại
  "exp_max": 100,                     // EXP cần để lên level (readme: tích lũy đủ 100 EXP)

  "hp": 100,                          // Sinh lực hiện tại (readme: HP 100/100)
  "hp_max": 100,                      // Sinh lực tối đa

  "energy": 100,                      // Năng lượng hiện tại (readme: Energy 100/100)
  "energy_max": 100,                  // Năng lượng tối đa (reset mỗi ngày 00:00)

  "gold": 0,                          // Vàng (tiền tệ trong game)

  // === BẢO VỆ CẤP (readme: User mới tặng 3 Khiên miễn phí) ===
  "shield_count": 3,                  // Số Khiên Bảo Hộ hiện có

  // === NHÂN VẬT (Hình dạng thay đổi theo Level) ===
  "character_stage": 1,               // Giai đoạn tiến hóa (1-5)
                                       // Lv 1-5 → stage 1 (Tân binh)
                                       // Lv 6-10 → stage 2 (Chiến binh)
                                       // Lv 11-15 → stage 3 (Hiệp sĩ)
                                       // Lv 16-20 → stage 4 (Tướng quân)
                                       // Lv 21+ → stage 5 (Shadow Monarch)

  // === THỜI GIAN ===
  "timezone": "Asia/Ho_Chi_Minh",     // Múi giờ local (cho cronjob)
  "created_at": "2026-06-02T00:00:00Z",
  "last_energy_reset": "2026-06-02T00:00:00Z"  // Lần cuối reset Energy
}
```

### Quy tắc xử lý (Backend logic):

| Sự kiện | Xử lý | Nguồn (readme.md) |
|---------|-------|-------------------|
| Đăng ký mới | `level=1, exp=0, hp=100, energy=100, gold=0, shield_count=3` | Phần A |
| EXP >= exp_max | `level += 1`, `exp = 0`, cập nhật `character_stage` | Phần A |
| HP = 0 + KHÔNG có Khiên | `level -= 1`, `gold *= 0.5` (mất 50%), `hp = 100` | Phần A |
| HP = 0 + CÓ Khiên | `shield_count -= 1`, `hp = 100`, KHÔNG mất level | Phần A |
| Mỗi ngày 00:00 (Cronjob) | `energy = energy_max` (reset) + quét quest trễ hạn | Phần D |

---

## COLLECTION 2: `quests`

> Nhiệm vụ do user tạo. Mỗi quest thuộc về 1 user.
> Tham chiếu: readme.md — Phần B (Quest & Weighting)

```json
{
  "_id": "ObjectId",
  "user_id": "ObjectId (trỏ về users._id)",  // Quest này của user nào

  // === THÔNG TIN QUEST ===
  "name": "Học Flutter",               // Tên nhiệm vụ
  "description": "Hoàn thành bài 5",   // Mô tả chi tiết
  "category": "Study",                 // Phân loại (Study/Exercise/Work/Other)

  // === ĐỘ KHÓ & TRỌNG SỐ (readme.md Phần B - công thức cố định) ===
  "difficulty": "E",                   // E (Easy) / C (Medium) / S (Hard)
  "energy_cost": 10,                   // E=10, C=20, S=30
  "exp_reward": 10,                    // E=10, C=20, S=30
  "gold_reward": 5,                    // E=5,  C=10, S=15
  "hp_penalty": 10,                    // E=10, C=20, S=30 (trừ HP khi trễ hạn)

  // === THỜI HẠN ===
  "deadline": "2026-06-03T15:00:00Z",  // Hạn chót hoàn thành

  // === TRẠNG THÁI ===
  "status": "active",                  // active / completed / failed
  "completed_at": null,                // Thời điểm hoàn thành (null nếu chưa)
  "created_at": "2026-06-02T10:00:00Z"
}
```

### Bảng trọng số cố định (Backend áp dụng khi user tạo quest):

| Difficulty | energy_cost | exp_reward | gold_reward | hp_penalty |
|-----------|-------------|------------|-------------|------------|
| **E** (Easy/Dễ) | 10 | 10 | 5 | 10 |
| **C** (Medium/Vừa) | 20 | 20 | 10 | 20 |
| **S** (Hard/Khó) | 30 | 30 | 15 | 30 |

### Quy tắc xử lý:

| Sự kiện | Xử lý | Nguồn |
|---------|-------|-------|
| User tạo quest | Backend tự điền energy_cost/exp_reward/gold_reward/hp_penalty theo difficulty | Phần B |
| User hoàn thành quest | `status = "completed"`, trừ Energy, cộng EXP + Gold. **Nếu hết Energy → vẫn complete nhưng KHÔNG nhận thưởng** | Phần A |
| Quest quá deadline (Cronjob) | `status = "failed"`, trừ HP theo hp_penalty | Phần B, D |

---

## COLLECTION 3: `shop_items`

> Danh sách vật phẩm bán trong cửa hàng.
> Tham chiếu: readme.md — Phần C (Item Shop)
> **Collection này KHÔNG thay đổi thường xuyên** — Admin định nghĩa sẵn.

```json
// Item 1: Bình Máu
{
  "_id": "ObjectId",
  "name": "Bình Máu",
  "name_en": "Health Potion",
  "description": "Hồi 20 HP. Dành cho người lười muốn chuộc lỗi.",
  "price": 50,                        // 50 Gold (readme Phần C)
  "effect_type": "hp",                // Tác dụng lên chỉ số nào
  "effect_value": 20,                 // Hồi bao nhiêu
  "icon": "healing"                   // Tên icon Flutter
}

// Item 2: Khiên Bảo Hộ
{
  "_id": "ObjectId",
  "name": "Khiên Bảo Hộ",
  "name_en": "Shield Protection",
  "description": "Đóng băng trừng phạt. Khi HP=0, dùng 1 Khiên thay vì mất Level.",
  "price": 150,                       // 150 Gold (readme Phần C)
  "effect_type": "shield",            // Tác dụng: thêm khiên
  "effect_value": 1,                  // +1 shield_count
  "icon": "shield"
}
```

---

## COLLECTION 4: `user_inventory`

> Kho đồ — user đã mua item nào, số lượng bao nhiêu.

```json
{
  "_id": "ObjectId",
  "user_id": "ObjectId (trỏ về users._id)",
  "item_id": "ObjectId (trỏ về shop_items._id)",
  "item_name": "Bình Máu",            // Lưu tên cho tiện hiển thị
  "quantity": 3,                       // Số lượng hiện có
  "last_purchased_at": "2026-06-02T10:00:00Z"
}
```

### Quy tắc xử lý:

| Sự kiện | Xử lý |
|---------|-------|
| User mua item | Kiểm tra `gold >= price` → trừ Gold → tăng quantity (hoặc tạo mới) |
| User dùng Bình Máu | `hp += 20` (không vượt hp_max), `quantity -= 1` |
| User dùng Khiên (tự động) | Khi HP=0: `shield_count -= 1` thay vì giáng cấp |

---

## COLLECTION 5: `achievements` (Dành cho tương lai)

> Danh sách thành tựu. Chưa triển khai ngay, để khung sẵn.

```json
{
  "_id": "ObjectId",
  "name": "First Quest",
  "description": "Hoàn thành nhiệm vụ đầu tiên",
  "icon": "star",
  "color": "#FFD700",
  "condition_type": "quests_completed",  // Loại điều kiện
  "condition_value": 1                   // Cần hoàn thành bao nhiêu
}
```

---

## LUỒNG DỮ LIỆU CHÍNH

```
┌─────────────────────────────────────────────────────────────┐
│                    LUỒNG HOÀN THÀNH QUEST                   │
│                                                             │
│  User bấm "Hoàn thành"                                     │
│       │                                                     │
│       ▼                                                     │
│  Kiểm tra Energy > 0?                                       │
│       │                                                     │
│   CÓ Energy          KHÔNG Energy                           │
│       │                    │                                │
│       ▼                    ▼                                │
│  - energy -= cost     - quest hoàn thành                    │
│  - exp += reward      - KHÔNG nhận thưởng                   │
│  - gold += reward                                           │
│       │                                                     │
│       ▼                                                     │
│  exp >= exp_max?                                            │
│       │                                                     │
│   ĐÚNG              SAI                                     │
│       │               │                                     │
│       ▼               ▼                                     │
│  LEVEL UP!        Lưu lại                                   │
│  level += 1                                                 │
│  exp = 0                                                    │
│  Cập nhật character_stage                                   │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    LUỒNG CRONJOB 00:00                       │
│                                                             │
│  Server chạy lúc 00:00 (theo timezone user)                 │
│       │                                                     │
│       ▼                                                     │
│  1. Quét tất cả quests có deadline < now() AND status=active│
│       │                                                     │
│       ▼                                                     │
│  2. Đánh dấu quest → status = "failed"                     │
│       │                                                     │
│       ▼                                                     │
│  3. Trừ HP user theo hp_penalty của quest                   │
│       │                                                     │
│       ▼                                                     │
│  4. Kiểm tra HP <= 0?                                       │
│       │                                                     │
│   HP <= 0                HP > 0                             │
│       │                    │                                │
│       ▼                    ▼                                │
│  Có shield_count > 0?  Lưu lại, xong                       │
│       │                                                     │
│   CÓ Khiên           KHÔNG Khiên                            │
│       │                    │                                │
│       ▼                    ▼                                │
│  shield -= 1          GIÁNG CẤP!                            │
│  hp = hp_max          level -= 1                            │
│                       gold *= 0.5 (mất 50%)                │
│                       hp = hp_max                           │
│                       Cập nhật character_stage              │
│       │                                                     │
│       ▼                                                     │
│  5. Reset energy = energy_max cho TẤT CẢ user              │
└─────────────────────────────────────────────────────────────┘
```

---

## BẢNG TIẾN HÓA NHÂN VẬT

| Level | Stage | Tên gọi | File ảnh | Mô tả |
|-------|-------|---------|----------|-------|
| 1-5 | 1 | Tân Binh | `character_lv1.png` | Shadow yếu ớt, không giáp |
| 6-10 | 2 | Chiến Binh | `character_lv2.png` | Shadow có giáp nhẹ + kiếm |
| 11-15 | 3 | Hiệp Sĩ | `character_lv3.png` | Shadow giáp nặng + đại kiếm |
| 16-20 | 4 | Tướng Quân | `character_lv4.png` | Shadow có cánh + song kiếm |
| 21+ | 5 | Shadow Monarch | `character_lv5.png` | Vương giả tối thượng |

### Công thức tính stage:
```javascript
function getCharacterStage(level) {
  if (level <= 5) return 1;
  if (level <= 10) return 2;
  if (level <= 15) return 3;
  if (level <= 20) return 4;
  return 5;
}
```
