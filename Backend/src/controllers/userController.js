// === USER CONTROLLER — LẤY THÔNG TIN NHÂN VẬT ===
const User = require('../models/User');

// GET /api/users/me — Profile user hiện tại
const getMe = async (req, res) => {
  try {
    const user = req.user; // middleware đã gán sẵn
    res.json({
      success: true,
      data: {
        id: user._id,
        email: user.email,
        username: user.username,
        title: user.title,
        level: user.level,
        exp: user.exp,
        exp_max: user.exp_max,
        hp: user.hp,
        hp_max: user.hp_max,
        energy: user.energy,
        energy_max: user.energy_max,
        gold: user.gold,
        shield_count: user.shield_count,
        character_stage: user.character_stage
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const bcrypt = require('bcryptjs');

// PUT /api/users/change-password
const changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    
    if (!currentPassword || !newPassword) {
      return res.status(400).json({ success: false, message: 'Please provide current and new password!' });
    }

    if (newPassword.length < 6) {
      return res.status(400).json({ success: false, message: 'New password must be at least 6 characters!' });
    }

    // Lấy user từ DB (kèm password_hash vì mặc định req.user không gọi trực tiếp từ db ở middleware)
    const user = await User.findById(req.user._id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found!' });
    }

    // Kiểm tra mật khẩu cũ
    const isMatch = await bcrypt.compare(currentPassword, user.password_hash);
    if (!isMatch) {
      return res.status(400).json({ success: false, message: 'Incorrect current password!' });
    }

    // Hash mật khẩu mới
    const salt = await bcrypt.genSalt(10);
    user.password_hash = await bcrypt.hash(newPassword, salt);
    await user.save();

    res.json({ success: true, message: 'Password changed successfully!' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// PUT /api/users/me
const updateMe = async (req, res) => {
  try {
    const { username } = req.body;
    if (!username) {
      return res.status(400).json({ success: false, message: 'Username is required!' });
    }

    const user = await User.findById(req.user._id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found!' });
    }

    user.username = username;
    await user.save();

    res.json({ success: true, message: 'Profile updated successfully!', data: { username: user.username } });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = { getMe, changePassword, updateMe };
