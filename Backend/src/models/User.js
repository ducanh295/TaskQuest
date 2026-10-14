const mongoose = require('mongoose');
const userSchema = new mongoose.Schema({
    //thoong tin tai khoan
    email: { type: String, required: true, unique: true },
    password_hash: { type: String, required: true },
    username: { type: String, required: true },
    title: { type: String, default: 'Shadow Soilder' },

    //chi so thang tieng
    level: { type: Number, default: 1 },
    exp: { type: Number, default: 0 },
    exp_max: { type: Number, default: 100 },
    character_stage: { type: Number, default: 1 },

    //Chi so sinh ton
    hp: { type: Number, default: 100 },
    hp_max: { type: Number, default: 100 },
    energy: { type: Number, default: 100 },
    energy_max: { type: Number, default: 100 },
    gold: { type: Number, default: 0 },

    //Bao ve cap
    shield_count: { type: Number, default: 3 },

    streak_count: { type: Number, default: 0 },
    streak_best: { type: Number, default: 0 },
    last_quest_completed_date: { type: Date, default: null },

    //Xac thuc email
    isVerified: { type: Boolean, default: false },
    verificationCode: { type: String, default: null },
    verificationExpires: { type: Date, default: null },

    //Reset mat khau
    resetPasswordCode: { type: String, default: null },
    resetPasswordExpires: { type: Date, default: null },

    // 
    created_at: { type: Date, default: Date.now },
});

const User = mongoose.model('User', userSchema);
module.exports = User;