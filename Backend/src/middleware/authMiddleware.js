const jwt = require('jsonwebtoken');
const User = require('../models/User');

const protect = async (req, res, next) => {
    try {
        //lấy token từ header
        const authHeader = req.headers.authorization;
        //kiếm tra có gửi token ko
        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({ success: false, message: 'No token provided !' });
        }


        //bỏ chữ bearer
        const token = authHeader.split(' ')[1];

        //giải mã token -> lấy ra {id: 'user_id' đã sign lúc login}
        const decoded = jwt.verify(token, process.env.JWT_SECRET);

        // tìm user trong DB theo id, bỏ password_hash ra khỏi kết quả
        const user = await User.findById(decoded.id).select('-password_hash');

        if (!user) {
            return res.status(401).json({ success: false, message: 'User not found !' });
        }
        //gán user và request > controller 
        req.user = user;

        //cho request đi tiếp vào controller
        next();
    } catch (error) {
        res.status(401).json({ success: false, message: 'Invalid token!' });
    }
};

module.exports = protect;