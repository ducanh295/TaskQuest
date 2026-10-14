const express = require('express');
const router = express.Router();

const {
    register, verifyEmail, resendVerification, login, forgotPassword, resetPassword
} = require('../controllers/authController');

router.post('/register', register);               // Đăng ký → gửi OTP email
router.post('/verify', verifyEmail);               // Nhập OTP → xác thực
router.post('/resend-verification', resendVerification); // Gửi lại OTP
router.post('/login', login);                      // Đăng nhập (cần verified)
router.post('/forgot-password', forgotPassword);   // Quên MK → gửi reset code
router.post('/reset-password', resetPassword);     // Nhập code + MK mới → đổi MK

module.exports = router;