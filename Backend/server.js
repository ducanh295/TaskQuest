
require('dotenv').config();

const express = require('express');  // Framework tạo API
const path = require('path');
const cors = require('cors');        // Cho phép Flutter kết nối vào
const connectDB = require('./src/config/db'); // Hàm kết nối MongoDB

// 3. Tạo app Express
const app = express();

// 4. Middleware (Bộ lọc chạy TRƯỚC mọi request)
app.use(cors());             
app.use(express.json());      
// 5. Import middleware bảo vệ route
const protect = require('./src/middleware/authMiddleware');
const seedShopItems = require('./src/utils/seedData');
const { startCronJobs } = require('./src/utils/cronjobs');

// 6. Route test
app.get('/', (req, res) => {
  res.json({
    message: '⚔️ TASKQUEST API Server đang hoạt động!',
    version: '1.0.0',
    status: 'online'
  });
});

// 7. Gắn routes
app.use('/api/auth', require('./src/routes/authRoutes'));          // PUBLIC — ai cũng gọi được
app.use('/api/quests', protect, require('./src/routes/questRoutes')); // PROTECTED — cần token
app.use('/api/users', protect, require('./src/routes/userRoutes'));   // PROTECTED — cần token
app.use('/api/shop', protect, require('./src/routes/shopRoutes'));    // PROTECTED — cần token
app.use('/api/admin', protect, require('./src/routes/adminRoutes'));  // PROTECTED — admin debug

// Serve Web Admin Panel
app.use('/admin', express.static(path.join(__dirname, 'public/admin')));

// 8. Kết nối DB → Seed data → Cronjob → Mở cổng
const PORT = process.env.PORT || 5000;

connectDB().then(async () => {
  await seedShopItems();  // tạo sẵn item shop nếu chưa có
  startCronJobs();        // đặt lịch cronjob 00:00
  app.listen(PORT, () => {
    console.log(`🚀 Server đang chạy tại: http://localhost:${PORT}`);
  });
});
