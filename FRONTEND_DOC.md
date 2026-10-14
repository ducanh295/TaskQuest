# 📗 FRONTEND DOCUMENTATION — TaskQuest Flutter App (Chi tiết)

---

## 1. THƯ VIỆN VÀ VAI TRÒ

| Thư viện | Vấn đề nó giải quyết | Nếu không có nó thì sao? | File nào dùng? |
|----------|----------------------|--------------------------|----------------|
| `dio` | Gọi HTTP request đến Backend (GET/POST/PUT/DELETE). Giống `axios` trong JS. | Phải dùng `http` thuần của Dart, không có interceptor, không auto-parse JSON | `api_service.dart` |
| `shared_preferences` | Lưu JWT token vào bộ nhớ điện thoại (key-value storage). Token còn = tự đăng nhập lại. | Mỗi lần tắt app phải đăng nhập lại | `api_service.dart` |
| `flutter_slidable` | Tạo hiệu ứng vuốt trái/phải trên quest card (giống app Mail trên iPhone). | Phải tự code gesture detector + animation phức tạp | `Dashboard_screens.dart`, `Quest_calendar_screens.dart` |
| `lottie` | Render animation JSON từ LottieFiles.com (file nhỏ, mượt, đẹp hơn GIF). | Phải dùng GIF (nặng, giật) hoặc tự code animation bằng Canvas | `level_up_overlay.dart` |
| `google_fonts` | Tải và dùng font từ Google Fonts (Roboto Mono) không cần download thủ công. | Phải tải file font, thêm vào assets, cấu hình pubspec.yaml | `main.dart` |
| `flutter_bloc` | State management (quản lý trạng thái). Hiện chưa triển khai, đang dùng setState(). | Không ảnh hưởng hiện tại. Khi app lớn sẽ cần. | *(chưa dùng)* |
| `equatable` | So sánh 2 object Dart dễ dàng (dùng kèm BLoC). | *(chưa dùng)* | *(chưa dùng)* |

---

## 2. LUỒNG KHỞI ĐỘNG APP (main.dart)

```
User mở app
    │
    ▼
main() → runApp(MyApp())
    │
    ▼
MyApp (MaterialApp)
    │
    │ Cấu hình theme toàn cục:
    │   scaffoldBackgroundColor: SystemColors.black     ← Nền đen cho MỌI Scaffold
    │   textTheme: GoogleFonts.robotoMonoTextTheme()    ← Font Roboto Mono cho MỌI text
    │   bodyColor: SystemColors.white                   ← Chữ trắng mặc định
    │
    │ TẠI SAO cấu hình ở đây?
    │ → Vì MaterialApp là "gốc rễ" của app.
    │   Mọi Screen bên trong đều thừa hưởng theme này.
    │   Không cần set font/màu nền lặp đi lặp lại trong từng screen.
    │
    │ home: LoginScreens()     ← Màn hình đầu tiên luôn là Login
    │
    ▼
LoginScreens
    │
    │ initState() → _checkAutoLogin()
    │   Kiểm tra: máy có lưu JWT token cũ không?
    │
    ├── CÓ TOKEN CŨ:
    │   │ Gọi ApiService.getProfile() để test token còn sống không
    │   ├── Token còn sống → Navigator.pushReplacement(MainShell)
    │   │   (Nhảy thẳng vào app, không cần đăng nhập lại)
    │   │   pushReplacement = XÓA LoginScreens khỏi stack → user không back lại được
    │   │
    │   └── Token hết hạn/lỗi → removeToken() → hiện form đăng nhập
    │       TẠI SAO xóa token? → Token cũ vô dụng, để lại gây lỗi
    │
    └── KHÔNG CÓ TOKEN:
        │ Hiện form đăng nhập (email + password)
        │
        ├── User bấm "ĐĂNG NHẬP":
        │   _handleLogin():
        │   1. Validate: email/password không rỗng?
        │   2. ApiService.login(identifier, password)
        │   3. Response success?
        │      ├── CÓ → ApiService.saveToken(token) → pushReplacement(MainShell)
        │      │   TẠI SAO lưu token? → Để lần sau mở app không cần đăng nhập lại
        │      └── KHÔNG → SnackbarHelper.showError("Invalid email or password!")
        │
        ├── User bấm "Đăng ký" → push(RegisterScreens)
        │   → Form đăng ký → API register → nhập OTP → API verify → auto login
        │
        └── User bấm "Quên mật khẩu?" → push(ForgotPasswordScreens)
            → Nhập email → API forgot-password → nhập OTP + mật khẩu mới → API reset-password
```

---

## 3. LUỒNG SAU KHI ĐĂNG NHẬP (MainShell)

```
MainShell (Scaffold)
    │
    │ Chứa 3 thành phần chính:
    │
    ├── ① PageView (body) ─────────────────────────────────────────
    │   │ Chứa 4 "trang" xếp ngang, chuyển bằng BottomNav:
    │   │
    │   │ Trang 0: DashboardContent ← Dashboard chính
    │   │ Trang 1: QuestListContent ← Lịch + Quest list
    │   │ Trang 2: ShopContent      ← Cửa hàng
    │   │ Trang 3: ProfileContent   ← Hồ sơ cá nhân
    │   │
    │   │ physics: NeverScrollableScrollPhysics()
    │   │ → TẮT vuốt ngang. Chỉ chuyển tab bằng nút BottomNav.
    │   │ TẠI SAO? → Vuốt ngang dễ bị nhầm với vuốt trái/phải trên quest card
    │
    ├── ② BottomNavigationBar ────────────────────────────────────
    │   │ 4 nút: Dashboard | Quest | Shop | Profile
    │   │ Bấm nút → _pageController.animateToPage(index)
    │   │ → PageView trượt đến trang tương ứng (animation 300ms)
    │
    └── ③ FloatingActionButton (+) ───────────────────────────────
        │ Nút tạo quest mới, nổi ở góc phải dưới
        │
        │ _currentTab != 3 ? FloatingActionButton(...) : null
        │ → Hiện ở tab 0,1,2 (Dashboard, Quest, Shop)
        │ → ẨN ở tab 3 (Profile)
        │ TẠI SAO ẩn ở Profile? → Profile chỉ xem thông tin, không tạo quest
        │
        │ Khi bấm (+):
        │   1. Navigator.push(CreateTaskScreens)
        │   2. Đợi user tạo xong → quay lại
        │   3. _dashboardKey.currentState?.loadData()  ← Refresh Dashboard
        │   4. _questListKey.currentState?.loadData()   ← Refresh Quest list
        │   TẠI SAO refresh cả 2? → Quest mới phải hiện ở cả Dashboard và Quest tab

★ CƠ CHẾ CROSS-TAB REFRESH (quan trọng):

    MainShell truyền callback xuống DashboardContent:
    
    DashboardContent(
      key: _dashboardKey,            ← GlobalKey để gọi loadData() từ bên ngoài
      onQuestChanged: () {           ← Callback khi quest thay đổi (complete/delete)
        _questListKey.currentState?.loadData();  ← Refresh tab Quest
      },
    )
    
    Luồng: User hoàn thành quest ở Dashboard
    → Dashboard gọi onQuestChanged()
    → MainShell nhận callback
    → Gọi QuestList.loadData() 
    → Tab Quest tự cập nhật danh sách
```

---

## 4. DASHBOARD — LUỒNG CHI TIẾT

```
DashboardContent (StatefulWidget)
    │
    │ === STATE (dữ liệu lưu trong bộ nhớ) ===
    │ _user: Map?      ← Thông tin user (level, hp, energy, gold...)
    │ _quests: List     ← Danh sách quest đang active
    │ _isLoading: bool  ← Đang tải dữ liệu?
    │ _countdownTimer   ← Timer cập nhật đếm ngược mỗi 60 giây
    │
    │ === KHỞI TẠO ===
    │ initState():
    │   loadData()           ← Gọi API lấy dữ liệu
    │   Timer.periodic(60s)  ← Mỗi 60 giây gọi setState()
    │       TẠI SAO? → Để countdown trên quest card tự cập nhật
    │       ("Còn 2h 30m" → "Còn 2h 29m" mà không cần user làm gì)
    │
    ▼
loadData()
    │ 1. ApiService.getProfile()  → lấy stats user
    │ 2. ApiService.getQuests()   → lấy danh sách quest
    │ 3. Lọc quest: chỉ giữ status == 'active'
    │    TẠI SAO lọc? → Dashboard chỉ hiện quest ĐANG LÀM
    │ 4. So sánh level cũ vs mới: nếu level tăng → hiện LevelUpOverlay
    │    TẠI SAO? → Phòng trường hợp admin buff level từ web panel
    │
    ▼
build() → Giao diện:
    │
    ├── HEADER ROW:
    │   [Avatar] [Username] [LV.xx]          [Gold 🪙]
    │   │ Bấm vào avatar → onGoToProfile() → MainShell chuyển sang tab Profile
    │
    ├── STAT BARS (3 thanh):
    │   HP     ████████░░░  180/180     ← Màu hpRed
    │   Energy ██████░░░░░  90/140      ← Màu energyCyan  
    │   EXP    ████░░░░░░░  45/220      ← Màu expWhite
    │   │ Mỗi thanh = LinearProgressIndicator
    │   │ value = current / max (ví dụ: 90/140 = 0.64 = 64%)
    │
    ├── CHARACTER DISPLAY:
    │   │ Widget CharacterDisplay(stage: user['character_stage'])
    │   │ → Hiện ảnh phase-X.png + aura glow theo stage (xem section 8)
    │
    └── QUEST LIST (Slidable cards):
        │ Mỗi quest card = Slidable widget:
        │
        │ ◄── VUỐT PHẢI ──►         ◄── VUỐT TRÁI ──►
        │ [✅ Complete]  │ Quest Card │  [✏️ Edit] [🗑️ Delete]
        │
        │ ★ Vuốt phải (hoàn thành quest):
        │   _completeQuest(questId):
        │   1. ApiService.completeQuest(questId)
        │   2. Response trả về: { rewarded, leveledUp, user }
        │   3. leveledUp == true?
        │      ├── CÓ → showLevelUpOverlay(context, data['user'])
        │      │   → Hiện full-screen overlay pháo hoa + Lottie
        │      └── KHÔNG → SnackbarHelper.showSuccess("+10 EXP +5 Gold")
        │   4. loadData() ← Refresh lại danh sách
        │   5. onQuestChanged() ← Báo cho MainShell refresh tab Quest
        │
        │ ★ Vuốt trái → Edit:
        │   Navigator.push(EditQuestScreens(quest: quest))
        │   → Mở form sửa, load data quest cũ vào form
        │   → User sửa xong → ApiService.updateQuest() → pop back
        │   → loadData() refresh
        │
        │ ★ Vuốt trái → Delete:
        │   _deleteQuest(questId):
        │   1. Hỏi xác nhận (showDialog)
        │   2. ApiService.deleteQuest(questId)
        │   3. loadData() refresh
```

---

## 5. QUEST TAB — LUỒNG CHI TIẾT

```
QuestListContent (StatefulWidget)
    │
    │ === STATE ===
    │ _allQuests: List     ← TẤT CẢ quest (active + completed + failed)
    │ _selectedDate        ← Ngày đang chọn trên lịch
    │ _weekStart           ← Thứ 2 đầu tuần đang hiện
    │
    │ === GIAO DIỆN (3 PHẦN) ===
    │
    ├── ① THANH LỊCH NGANG (Week Calendar) ──────────────────────
    │   │ 7 ô tròn: CN T2 T3 T4 T5 T6 T7
    │   │ Ngày hôm nay = nền Cyan
    │   │ Ngày đang chọn = viền Cyan
    │   │
    │   │ Bấm vào bất kỳ ngày nào → _showFullCalendarModal()
    │   │   → Mở BottomSheet chứa lịch tháng đầy đủ
    │   │
    │   │ Mũi tên ◀ ▶ → Lùi/tiến 1 tuần
    │   │ Nút "Today" → Quay về ngày hôm nay
    │
    ├── ② ACTIVE QUEST LIST ─────────────────────────────────────
    │   │ _activeQuests = _allQuests.where(status == 'active')
    │   │ Hiện TẤT CẢ quest đang active (KHÔNG lọc theo ngày)
    │   │ TẠI SAO không lọc? → Vì user cần thấy MỌI việc đang cần làm
    │   │
    │   │ Mỗi card = Slidable (vuốt trái/phải giống Dashboard)
    │   │ Có countdown: "Còn 2h 30m" / "🔥 Còn 15m" / "⏰ Quá hạn!"
    │   │ Countdown < 6h → chuyển màu vàng cảnh báo
    │   │ Quá hạn → chuyển màu đỏ
    │
    └── ③ NÚT LỊCH SỬ (icon 📜 góc phải) ──────────────────────
        │ Bấm → _showHistoryModal()
        │ → Mở BottomSheet chia 2 section:
        │   ✅ Hoàn thành: danh sách quest completed
        │   💀 Thất bại: danh sách quest failed
        │
        │ Mỗi card hiện: icon, tên quest, mô tả, rank badge

★ FULL CALENDAR MODAL (lịch tháng popup):

    _FullCalendarModal (StatefulWidget riêng)
    │
    │ Nhận: initialDate, allQuests, onDateSelected callback
    │
    │ Header: ◀ Tháng 6, 2026 ▶
    │   Mũi tên = _changeMonth(±1) = lùi/tiến 1 tháng
    │
    │ Grid 7×6 = 42 ô:
    │   Mỗi ô = 1 ngày trong tháng
    │   Ngày hôm nay = viền Cyan
    │   Ngày đang chọn = nền Cyan nhạt
    │   Ngày có quest = CHẤM VÀNG nhỏ bên dưới số
    │
    │ _getQuestCountForDay(date):
    │   Đếm quest có deadline/completed_at trùng ngày đó
    │   → Nếu > 0 → hiện chấm vàng
    │
    │ Bấm vào ngày → onDateSelected(date) → đóng modal
    │ → Thanh lịch ngang ở ngoài cập nhật theo ngày đã chọn
```

---

## 6. CÁCH GỌI API — GIẢI THÍCH TỪNG BƯỚC

### 6.1. Token là gì? Tại sao cần?

```
Login thành công → Backend trả: { token: "eyJhbGciOiJIUz..." }

Token này = "chìa khóa ra vào"
  - Bên trong chứa: { id: "user_mongo_id", iat: timestamp, exp: 7 ngày sau }
  - Backend ký bằng JWT_SECRET (chỉ server biết)
  - Không ai giả mạo được vì không biết JWT_SECRET

Flutter lưu token vào SharedPreferences (bộ nhớ máy)
  - SharedPreferences = ổ cứng mini trên điện thoại
  - Tắt app, mở lại → token vẫn còn → tự đăng nhập lại

Mỗi lần gọi API cần auth → gắn token vào header:
  Authorization: Bearer eyJhbGciOiJIUz...
```

### 6.2. ApiService hoạt động như thế nào?

```dart
// api_service.dart — Class tĩnh (static), không cần tạo instance

class ApiService {
  // ① Dio instance — cấu hình 1 lần, dùng mãi
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:5000/api',  // 10.0.2.2 = máy thật (từ góc nhìn emulator)
    connectTimeout: Duration(seconds: 10),  // Timeout 10 giây
    receiveTimeout: Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},  // Luôn gửi JSON
  ));

  // ② Lưu/Đọc/Xóa token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();  // Mở "ổ cứng mini"
    await prefs.setString('jwt_token', token);             // Lưu key-value
  }
  static Future<String?> getToken() async { ... }    // Đọc ra
  static Future<void> removeToken() async { ... }    // Xóa (đăng xuất)

  // ③ Tạo header có token
  static Future<Options> _authHeader() async {
    final token = await getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
    // → Header: "Authorization: Bearer eyJhbGci..."
  }

  // ④ Các method gọi API
  //    API PUBLIC (không cần token):
  static Future<Response> login(identifier, password) async {
    return await _dio.post('/auth/login', data: { ... });
  }

  //    API PROTECTED (cần token):
  static Future<Response> getProfile() async {
    return await _dio.get('/users/me', options: await _authHeader());
    //                                 ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    //                                 PHẢI có token, không có → 401
  }
}
```

### 6.3. Screen gọi API — Pattern chuẩn

```dart
// ★ PATTERN MỌI SCREEN ĐỀU TUÂN THEO:

Future<void> loadData() async {
  setState(() => _isLoading = true);          // Bật loading spinner

  try {
    final response = await ApiService.getProfile();  // Gọi API
    final data = response.data;                      // Lấy JSON body

    if (mounted) {                            // Kiểm tra widget còn tồn tại?
      setState(() {                            // Cập nhật UI
        _user = data['data'];
        _isLoading = false;                    // Tắt loading spinner
      });
    }

  } on DioException catch (e) {               // Dio throw error khi status != 2xx
    if (mounted) {
      String message = 'Connection error!';
      if (e.response != null) {
        message = e.response?.data['message'] ?? 'Failed!';
        // Backend trả: { success: false, message: "Invalid token!" }
        // → Lấy message ra hiện cho user
      }
      SnackbarHelper.showError(context, message);
    }
  }
}

// TẠI SAO kiểm tra "mounted"?
// → Vì API call là async. Trong lúc chờ response, user có thể đã
//   thoát screen (back). Nếu gọi setState() trên widget đã bị dispose
//   → crash app. "mounted" = widget còn sống → an toàn để setState().
```

---

## 7. SHOP — LUỒNG MUA VÀ SỬ DỤNG ITEM

```
ShopContent (StatefulWidget)
    │
    │ 2 tab: [Shop] [Inventory]
    │ Chuyển tab bằng biến _currentTab (0 = Shop, 1 = Inventory)
    │
    ├── TAB SHOP:
    │   │ loadShopItems() → ApiService.getShopItems()
    │   │ → Hiện danh sách: Bình Máu (50🪙), Khiên (150🪙)
    │   │
    │   │ Bấm [BUY]:
    │   │   1. ApiService.buyItem(itemId)
    │   │   2. Backend: kiểm tra đủ gold? → trừ gold → thêm vào inventory
    │   │   3. Response: { gold_remaining, quantity }
    │   │   4. Refresh cả shop + inventory
    │   │
    │   │ TẠI SAO cần refresh inventory khi mua?
    │   │ → Vì item vừa mua phải hiện ở tab Inventory
    │
    └── TAB INVENTORY:
        │ loadInventory() → ApiService.getInventory()
        │ → Hiện: Bình Máu ×3 [USE], Khiên ×1 [USE]
        │
        │ Bấm [USE]:
        │   1. ApiService.useItem(itemId)
        │   2. Backend: áp dụng hiệu ứng
        │      ├── effect_type = 'hp' → user.hp += 20 (không vượt hp_max)
        │      └── effect_type = 'shield' → user.shield_count += 1
        │   3. quantity -= 1
        │   4. Refresh inventory
```

---

## 8. CHARACTER DISPLAY — WIDGET NHÂN VẬT

```
CharacterDisplay(stage: 3)
    │
    │ Nhận: stage (1-5) = phase nhân vật hiện tại
    │
    │ ★ Chọn ảnh theo stage:
    │   stage 1 → 'assets/Character/phase-1.png'
    │   stage 2 → 'assets/Character/phase-2.png'
    │   stage 3 → 'assets/Character/phase-3.png'
    │   stage 4 → 'assets/Character/phase-4.png'
    │   stage 5 → phase-4.png (chưa có ảnh riêng)
    │
    │ ★ Chọn màu aura theo stage:
    │   stage 1: Glow = Xanh thép #4488FF    / Shadow = Cyan #00E5FF
    │   stage 2: Glow = Tím ma quỷ #9933FF   / Shadow = Tím đậm #6600CC
    │   stage 3: Glow = Trắng thánh #FFFFFF   / Shadow = Vàng cổ #CCBB88
    │   stage 4: Glow = Đỏ quỷ #FF4444       / Shadow = Cam lửa #FF8800
    │   stage 5: Glow = Vàng hoàng kim #FFD700 / Shadow = Vàng cam #FFAA00
    │
    │ ★ Hiệu ứng Aura:
    │   AnimationController loop vô hạn (1.5 giây/chu kỳ)
    │   → opacity nhấp nháy 0.3 ↔ 0.8
    │   → RadialGradient từ màu Glow → transparent
    │   → BoxShadow(color: shadowColor, blurRadius: 30)
    │   → Tạo cảm giác "hào quang tỏa ra rung rung"
    │
    │ ★ Bệ đứng:
    │   Container màu pedestalBase (#050510)
    │   Gradient từ đen → trong suốt ở trên
    │   → Nhân vật trông như đứng trên bệ đá
```

---

## 9. LEVEL-UP OVERLAY — HIỆU ỨNG LÊN CẤP

```
showLevelUpOverlay(context, userStats)
    │
    │ Tạo OverlayEntry (phủ trên TOÀN BỘ app, kể cả BottomNav)
    │ TẠI SAO dùng Overlay thay Dialog?
    │ → Dialog bị giới hạn trong Scaffold. Overlay phủ TRÊN MỌI THỨ.
    │
    │ ★ 5 ANIMATION CONTROLLERS chạy song song:
    │
    │ _fadeController (600ms):
    │   Toàn overlay từ trong suốt → hiện ra
    │
    │ _shockwaveController (1200ms):
    │   Vòng tròn vàng bung từ tâm ra 300px rồi mờ dần
    │
    │ _particleController (2000ms):
    │   60 hạt particle bắn ra tứ phía:
    │   - Mỗi hạt có: góc ngẫu nhiên, tốc độ ngẫu nhiên, kích thước ngẫu nhiên
    │   - Màu: vàng / cyan / trắng / phase5Glow / cam
    │   - Bay ra xa rồi mờ dần
    │
    │ _pulseController (1500ms, LOOP):
    │   Nhấp nháy glow trên chữ "LEVEL UP!" (sáng ↔ mờ)
    │
    │ _textController (800ms):
    │   Text zoom từ 0 → 1 với curve Curves.elasticOut
    │   → Tạo hiệu ứng "nảy" khi text xuất hiện
    │
    │ ★ CHUỖI ANIMATION:
    │   fadeIn → (300ms delay) → shockwave + particles → (300ms) → text bounce
    │
    │ ★ 5 LAYERS XẾP CHỒNG (Stack):
    │   Layer 1: Nền đen 85% opacity (bấm = đóng overlay)
    │   Layer 2: Shockwave ring (vòng tròn vàng bung ra)
    │   Layer 3: 60 particles (hạt năng lượng)
    │   Layer 4: Lottie.asset(...) (animation confetti từ LottieFiles)
    │            → frameRate: 30fps, renderCache: raster (chống lag)
    │   Layer 5: Text "LEVEL UP!" + "LEVEL 99" + Stats + Nút "AWESOME!"
    │            → decoration: TextDecoration.none (bỏ gạch chân)
    │
    │ ★ TỰ ĐÓNG sau 6 giây hoặc bấm bất kỳ đâu
```

---

## 10. SYSTEM COLORS — TẠI SAO PHẢI TẬP TRUNG MÀU?

```
Trước khi chuẩn hóa:
  Dashboard:  Color(0xFF00E5FF)   ← Hardcode
  Login:      Colors.cyan         ← Sai tone  
  Profile:    Color(0xFF00E4FF)   ← Gần giống nhưng KHÁC 1 chút
  → 3 file dùng 3 màu "cyan" khác nhau → UI không đồng nhất

Sau khi chuẩn hóa:
  Dashboard:  SystemColors.neonCyan   ← Cùng 1 nguồn
  Login:      SystemColors.neonCyan   ← Cùng 1 nguồn
  Profile:    SystemColors.neonCyan   ← Cùng 1 nguồn
  → Muốn đổi cyan sang xanh dương? Sửa 1 dòng trong system_colors.dart → XONG

★ QUY TẮC:
  ✅ ĐÚNG:  SystemColors.neonCyan
  ❌ SAI:   Colors.blue / Color(0xFF00E5FF) / Colors.cyan
  → KHÔNG BAO GIỜ dùng Colors.xxx hay Color(0x...) trực tiếp trong UI code
```

---

## 11. SNACKBAR HELPER — HIỂN THỊ THÔNG BÁO

```dart
// Thay vì viết 10 dòng ScaffoldMessenger mỗi lần:
SnackbarHelper.showSuccess(context, 'Quest hoàn thành!');  // Nền xanh lá
SnackbarHelper.showError(context, 'Không đủ Gold!');       // Nền đỏ
SnackbarHelper.showWarning(context, 'Hết Energy!');        // Nền cam
SnackbarHelper.showInfo(context, 'Đang tải...');           // Nền xanh dương

// TẠI SAO tách ra helper?
// → Đảm bảo mọi snackbar trong app đều cùng style, cùng duration,
//   cùng animation. Không ai viết snackbar khác kiểu.
```

---

## 12. LUỒNG TẠO QUEST — TỪ UI ĐẾN DATABASE

```
User bấm (+) ở MainShell
    │
    ▼
Navigator.push(CreateTaskScreens)
    │ Form gồm: Tên / Mô tả / Category / Difficulty / Deadline
    │
    │ ★ Chọn Difficulty (3 ô E/C/S):
    │   Mỗi ô hiện thông tin cost/reward:
    │   E: -10 Energy, +10 EXP, +5 Gold
    │   C: -20 Energy, +25 EXP, +12 Gold
    │   S: -30 Energy, +45 EXP, +25 Gold
    │   → User thấy rõ rủi ro vs phần thưởng trước khi chọn
    │
    │ ★ Chọn Deadline:
    │   showDatePicker() → chọn ngày
    │   showTimePicker() → chọn giờ
    │   → Combine thành DateTime → chuyển sang ISO 8601 string
    │
    │ Bấm "CREATE QUEST":
    │
    ▼
ApiService.createQuest({
  'name': 'Học Flutter',
  'description': 'Chapter 5',
  'category': 'Study',
  'difficulty': 'C',              ← Chỉ gửi ký hiệu, KHÔNG gửi cost/reward
  'deadline': '2026-06-09T23:59'
})
    │
    │ TẠI SAO không gửi cost/reward?
    │ → Vì Backend tự tính bằng getDifficultyStats('C')
    │   Nếu Flutter gửi → user có thể hack sửa data = reward cao bất thường
    │
    ▼
Backend: questController.createQuest()
    │ getDifficultyStats('C') → { energy_cost:20, exp_reward:25, gold_reward:12, hp_penalty:20 }
    │ Quest.create({ ...body, ...stats })
    │ → Lưu vào MongoDB
    │
    ▼
Response: { success: true, data: quest }
    │
    ▼
Flutter: Navigator.pop() → Quay lại MainShell
    │ MainShell: dashboardKey.loadData() + questListKey.loadData()
    │ → Cả 2 tab tự refresh → quest mới hiện lên
```
