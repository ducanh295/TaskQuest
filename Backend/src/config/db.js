// ===== KẾT NỐI DATABASE (MongoDB) =====
// File này chỉ làm 1 việc duy nhất: Kết nối tới MongoDB
// Được gọi từ server.js khi khởi động app

const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    // mongoose.connect() = "Mở cửa nhà kho MongoDB"
    // process.env.MONGO_URI = lấy link kết nối từ file .env
    const conn = await mongoose.connect(process.env.MONGO_URI);

    console.log(`✅ MongoDB đã kết nối: ${conn.connection.host}`);
  } catch (error) {
    console.error(`❌ Lỗi kết nối MongoDB: ${error.message}`);
    process.exit(1); // Thoát app nếu không kết nối được DB
  }
};

module.exports = connectDB;
