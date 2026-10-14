// === AUTH CONTROLLER — ĐĂNG KÝ + XÁC THỰC + ĐĂNG NHẬP + RESET MẬT KHẨU ===
const User = require('../models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { generateOTP, sendVerificationEmail, sendResetPasswordEmail } = require('../utils/emailService');

// === ĐĂNG KÝ (gửi mã xác thực về email) ===
const register = async (req, res) => {
    try {
        const { email, password, username } = req.body; //lấy data từ flutter
        // kiểm tra email đã tồn tại chưa
        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ success: false, message: 'Email already in use!' });
        }

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        // Tạo OTP 6 số + hạn 10 phút
        const otp = generateOTP();
        const otpExpires = new Date(Date.now() + 10 * 60 * 1000); // 10 phút

        const user = await User.create({
            email,
            password_hash: hashedPassword,
            username,
            isVerified: false,
            verificationCode: otp,
            verificationExpires: otpExpires,
        });

        // Gửi email chứa mã OTP
        await sendVerificationEmail(email, otp);

        res.status(201).json({
            success: true,
            message: 'Register successful! Check your email for verification code.',
            userId: user._id,
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// === XÁC THỰC EMAIL BẰNG OTP ===
const verifyEmail = async (req, res) => {
    try {
        const { email, code } = req.body;

        const user = await User.findOne({ email });
        if (!user) {
            return res.status(404).json({ success: false, message: 'User not found!' });
        }
        if (user.isVerified) {
            return res.status(400).json({ success: false, message: 'Already verified!' });
        }

        // Kiểm tra mã OTP + còn hạn không
        if (user.verificationCode !== code) {
            return res.status(400).json({ success: false, message: 'Invalid verification code!' });
        }
        if (user.verificationExpires < new Date()) {
            return res.status(400).json({ success: false, message: 'Code expired! Request a new one.' });
        }

        // Xác thực thành công
        user.isVerified = true;
        user.verificationCode = null;
        user.verificationExpires = null;
        await user.save();

        // Tạo JWT token (đăng nhập luôn sau khi xác thực)
        const token = jwt.sign(
            { id: user._id },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
        );

        res.json({
            success: true,
            message: 'Email verified! Welcome to TaskQuest.',
            token,
            user: {
                id: user._id,
                email: user.email,
                username: user.username,
                level: user.level,
                character_stage: user.character_stage
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// === GỬI LẠI MÃ XÁC THỰC ===
const resendVerification = async (req, res) => {
    try {
        const { email } = req.body;
        const user = await User.findOne({ email });

        if (!user) {
            return res.status(404).json({ success: false, message: 'User not found!' });
        }
        if (user.isVerified) {
            return res.status(400).json({ success: false, message: 'Already verified!' });
        }

        // Tạo OTP mới
        const otp = generateOTP();
        user.verificationCode = otp;
        user.verificationExpires = new Date(Date.now() + 10 * 60 * 1000);
        await user.save();

        await sendVerificationEmail(email, otp);

        res.json({ success: true, message: 'New verification code sent!' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// === ĐĂNG NHẬP (chỉ cho tài khoản đã xác thực) ===
const login = async (req, res) => {
    try {
        const { identifier, email, password } = req.body;
        const loginId = identifier || email; // chấp nhận cả 2 key

        // Tìm user bằng email HOẶC username
        const user = await User.findOne({
            $or: [{ email: loginId }, { username: loginId }]
        });
        if (!user) {
            return res.status(400).json({ success: false, message: 'Invalid email or password!' });
        }

        // Kiểm tra đã xác thực email chưa
        if (!user.isVerified) {
            return res.status(403).json({
                success: false,
                message: 'Email not verified! Check your inbox.',
                needVerification: true,
                email: user.email,
            });
        }

        const isMatch = await bcrypt.compare(password, user.password_hash);
        if (!isMatch) {
            return res.status(400).json({ success: false, message: 'Invalid email or password!' });
        }

        // tạo JWT token
        const token = jwt.sign(
            { id: user._id },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
        );

        res.json({
            success: true,
            message: 'Login successful!',
            token,
            user: {
                id: user._id,
                email: user.email,
                username: user.username,
                level: user.level,
                character_stage: user.character_stage
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// === QUÊN MẬT KHẨU (gửi mã reset về email) ===
const forgotPassword = async (req, res) => {
    try {
        const { email } = req.body;
        const user = await User.findOne({ email });

        if (!user) {
            // Không báo email không tồn tại (bảo mật)
            return res.json({ success: true, message: 'If email exists, reset code has been sent.' });
        }

        const otp = generateOTP();
        user.resetPasswordCode = otp;
        user.resetPasswordExpires = new Date(Date.now() + 10 * 60 * 1000); // 10 phút
        await user.save();

        await sendResetPasswordEmail(email, otp);

        res.json({ success: true, message: 'If email exists, reset code has been sent.' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// === ĐẶT LẠI MẬT KHẨU ===
const resetPassword = async (req, res) => {
    try {
        const { email, code, newPassword } = req.body;
        const user = await User.findOne({ email });

        if (!user) {
            return res.status(404).json({ success: false, message: 'User not found!' });
        }

        // Kiểm tra mã reset
        if (user.resetPasswordCode !== code) {
            return res.status(400).json({ success: false, message: 'Invalid reset code!' });
        }
        if (user.resetPasswordExpires < new Date()) {
            return res.status(400).json({ success: false, message: 'Code expired! Request a new one.' });
        }

        // Băm mật khẩu mới
        const salt = await bcrypt.genSalt(10);
        user.password_hash = await bcrypt.hash(newPassword, salt);
        user.resetPasswordCode = null;
        user.resetPasswordExpires = null;
        await user.save();

        res.json({ success: true, message: 'Password reset successful! You can login now.' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

module.exports = { register, verifyEmail, resendVerification, login, forgotPassword, resetPassword };
